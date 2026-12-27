import cstd_smoke;
import std;

#if defined(_WIN32)
#define CSTD_SMOKE_API __declspec(dllexport)
#else
#define CSTD_SMOKE_API __attribute__((visibility("default")))
#endif

extern "C" CSTD_SMOKE_API int cstd_smoke_run(int x) {
    int res = run_full_stl_check(x);
    return (res > 0) ? res : -std::abs(res);
}
