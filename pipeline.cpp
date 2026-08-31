#include <iostream>
#include <fstream>
#include <string>
#include <cstdlib>
#include <vector>
#include <regex>
#include <sys/wait.h>
// Helper to run shell commands (Yosys, ABC, CaDiCaL)
void run_command(const std::string& cmd) {
    std::cout << "[EXEC] " << cmd << "\n";
    int result = std::system(cmd.c_str());
    if (result == -1) {
        std::cerr << "[ERROR] Failed to spawn process for: " << cmd << "\n";
        exit(1);
    }
    if (WIFEXITED(result) && WEXITSTATUS(result) != 0) {
        std::cerr << "[ERROR] Command failed with exit code: " << WEXITSTATUS(result) << "\n";
        exit(1);
    }
}

// Phase 1: Baseline Toolchain
// Phase 1: Baseline Toolchain
void synthesize_to_cnf(const std::string& verilog_file, const std::string& top_module) {
    std::string base_name = verilog_file.substr(0, verilog_file.find_last_of('.'));
    std::string blif_file = base_name + ".blif";
    std::string cnf_file = base_name + ".cnf";

    // 1. Yosys: Verilog -> BLIF
    std::string yosys_script = "read_verilog " + verilog_file + "; hierarchy -check -top " + top_module + "; proc; opt; techmap; opt; write_blif " + blif_file;
    run_command("yosys -p '" + yosys_script + "' -q");

    // 2. ABC: BLIF -> DIMACS CNF
    std::string abc_script = "read_blif " + blif_file + "; strash; write_cnf " + cnf_file;
    run_command("abc -q '" + abc_script + "'");

    // 3. CaDiCaL: SAT Solving
    std::cout << "\n[PHASE 1] Running Baseline SAT on " << cnf_file << "...\n";
    std::string cadical_cmd = "cadical " + cnf_file;
    int result = std::system(cadical_cmd.c_str());

    int exit_code = WIFEXITED(result) ? WEXITSTATUS(result) : -1;
    if (exit_code == 10) {
        std::cout << "[!] SATISFIABLE: Circuits are NOT equivalent. Counter-example found.\n";
    } else if (exit_code == 20) {
        std::cout << "[+] UNSATISFIABLE: Circuits are formally equivalent.\n";
    } else {
        std::cerr << "[-] CaDiCaL failed with exit code: " << exit_code << "\n";
    }
}

// Phase 2: Local LLM Integration via System cURL
void query_local_llm(const std::string& spec_file, const std::string& impl_file) {
    std::cout << "\n[PHASE 2] Querying Local Ollama Model for Cut-Points...\n";
    
    // In a real execution, you would read the spec and impl files and pass them here.
    std::string prompt = "Analyze the structural differences between these two Verilog arithmetic modules. Identify 3 pairs of internal wires that act as functionally equivalent cut-points. Output strictly as JSON arrays containing 'spec_wire' and 'impl_wire' keys.";
    
    // Ping the local Ollama instance (No internet required)
    std::string curl_cmd = R"(curl -s http://localhost:11434/api/generate -d '{"model": "qwen2.5-coder:7b", "prompt": ")" + prompt + R"(", "stream": false, "format": "json"}' > llm_output.json)";
    
    run_command(curl_cmd);
    std::cout << "[SUCCESS] Local LLM predictions saved to llm_output.json\n";
}

// Phase 2: Parse the LLM's text output back into the verification framework
std::vector<std::pair<std::string, std::string>> parse_llm_output(const std::string& filename) {
    std::vector<std::pair<std::string, std::string>> cut_points;
    std::ifstream file(filename);

    if (!file.is_open()) {
        std::cerr << "[ERROR] Could not open LLM output file: " << filename << "\n";
        return cut_points;
    }

    std::string content((std::istreambuf_iterator<char>(file)), std::istreambuf_iterator<char>());

    static const std::regex wire_regex(
        "\"spec_wire\"\\s*:\\s*\"([^\"]+)\"\\s*,\\s*\"impl_wire\"\\s*:\\s*\"([^\"]+)\""
    );

    std::cout << "\n[PHASE 2] Extracted Cut-Points from Local LLM:\n";
    for (auto it = std::sregex_iterator(content.begin(), content.end(), wire_regex);
         it != std::sregex_iterator(); ++it) {
        const std::smatch& match = *it;
        cut_points.emplace_back(match[1].str(), match[2].str());
        std::cout << " [+] Identified Equivalence: " << match[1] << " <==> " << match[2] << "\n";
    }

    if (cut_points.empty()) {
        std::cout << " [-] No valid cut-points found in LLM output. Model may have hallucinated formatting.\n";
    }

    return cut_points;
}

int main(int argc, char* argv[]) {
    if (argc < 3) {
        std::cerr << "Usage: ./pipeline <miter_verilog_file> <top_module>\n";
        return 1;
    }

    std::string verilog_miter = argv[1];
    std::string top_module = argv[2];

    // Execute Phase 1: Synthesize and check baseline timing
    synthesize_to_cnf(verilog_miter, top_module);
    
    // Execute Phase 2: Query the local model and parse the structural hints
    // Note: You will need a dummy spec.v and impl.v file in your directory to simulate this fully.
    // query_local_llm("spec.v", "impl.v"); 
    // std::vector<std::pair<std::string, std::string>> hints = parse_llm_output("llm_output.json");

    return 0;
}
