import cstd_smoke;
import std;

int main() {
    int res = run_full_stl_check(7);
    std::println("cstd_smoke_bin: result={}", res);
    return (res > 0) ? 0 : 1;
}
