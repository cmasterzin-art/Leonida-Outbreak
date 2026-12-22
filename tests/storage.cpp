// Compile with VISE v0.9.1 plugins/luau/src/storage.cpp (C++20).
#include "storage.hpp"
#include <iostream>
#include <string>

int main(int argc, char** argv) {
    if (argc != 2) return 1;
    vise::luau::ScriptStorage store(argv[1], 262144);
    if (!store.load() || !store.get("outbreak1")) return 2;
    if (!store.set("probe", true) || !store.load() || !store.get("probe")) return 3;
    if (store.set("oversize", std::string(262145, 'a'))) return 4;
    if (!store.load() || store.get("oversize") || !store.remove("probe")) return 5;
    std::cout << "OK | VISE ScriptStorage, disk reload and oversized write rejection | "
              << store.size() << " keys | " << std::filesystem::file_size(argv[1]) << " bytes\n";
}
