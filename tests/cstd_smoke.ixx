export module cstd_smoke;

import std;

namespace {

std::expected<std::string, int> format_payload(int seed, std::span<const int> items) {
    if (seed < 0) {
        return std::unexpected(-10);
    }
    int sum = 0;
    for (int v : items | std::views::filter([](int x) { return (x % 2) == 0; })) {
        sum += v;
    }
    return std::format("seed={}|even_sum={}|pi={:.2f}", seed, sum, std::numbers::pi);
}

} // namespace

export int run_full_stl_check(int seed) {
    // 1. vector + ranges::sort + for_each + span + views::filter + expected + format + numbers::pi
    std::vector<int> data{seed + 9, seed + 2, seed + 6, seed + 1, seed + 4};
    std::ranges::sort(data);
    std::for_each(data.begin(), data.end(), [](int& x) { x += 0; });
#ifdef _LIBCPP_ENABLE_EXPERIMENTAL
    std::for_each(std::execution::par, data.begin(), data.end(), [](int& x) { x += 0; });
#endif

    auto formatted = format_payload(seed, std::span<const int>{data});
    if (!formatted) {
        return formatted.error();
    }

    // 2. unordered_map + string
    std::unordered_map<std::string, int> table;
    table.emplace("payload_len", static_cast<int>(formatted->size()));
    table.emplace("min_elem", data.front());

    // 3. variant + visit
    std::variant<int, std::string> cell = *formatted;
    int variant_score = std::visit([](const auto& v) -> int {
        using T = std::decay_t<decltype(v)>;
        if constexpr (std::is_same_v<T, int>) {
            return v;
        } else {
            return static_cast<int>(v.size());
        }
    }, cell);

    // 4. filesystem::path
    std::filesystem::path p = std::filesystem::path("/data/local/tmp") / "cstd_smoke" / "state.bin";
    int path_score = static_cast<int>(p.filename().string().size());

    // 5. chrono + atomic + jthread
    auto t0 = std::chrono::steady_clock::now();
    std::atomic<int> counter{0};
    {
        std::jthread worker([&counter, seed]() {
            counter.fetch_add(seed + 13, std::memory_order_relaxed);
        });
    }
    auto elapsed_ms = std::chrono::duration_cast<std::chrono::milliseconds>(
        std::chrono::steady_clock::now() - t0).count();

    // 6. bit_cast
    float sample = 1.5f;
    std::uint32_t bits = std::bit_cast<std::uint32_t>(sample);
    int bit_score = (bits == 0x3fc00000u) ? 7 : -99;
    if (bit_score < 0) {
        return bit_score;
    }

    int total = table["payload_len"] + table["min_elem"] + variant_score +
                path_score + counter.load(std::memory_order_relaxed) + bit_score +
                (elapsed_ms >= 0 ? 1 : 0);
    return total > 0 ? total : -1;
}
