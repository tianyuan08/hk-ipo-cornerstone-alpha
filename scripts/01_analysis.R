# scripts/01_analysis.R
library(tidyverse)

# 1. 全局参数（方便面试时说“改参数即可重跑”）
mega_ipo_cutoff_hkd_m <- 10000  # 100亿港元以上视为超大盘IPO

# 2. 读取冻结快照数据
deals <- read_csv("data/raw/ipo_cornerstone_sample.csv", show_col_types = FALSE)

# 3. 数据质量断言检查 (Data Sanity Checks)
stopifnot(
  "存在重复 ticker" = !any(duplicated(deals$ticker)),
  "发行价必须大于0" = all(deals$offer_price > 0, na.rm = TRUE)
)

# 4. 计算超额收益 (Alpha) 并标记超大盘
deals_clean <- deals %>%
  mutate(
    alpha_180d = day180_ret - hsi_day180_ret,
    is_mega_ipo = proceeds_hkd_m >= mega_ipo_cutoff_hkd_m
  )

# 5. 核心分组汇总（全样本 vs 剔除超大盘稳健性检验）
summary_all <- deals_clean %>%
  group_by(top_cornerstone_type) %>%
  summarise(
    sample = "All Deals",
    n = n(),
    median_alpha_180d = median(alpha_180d, na.rm = TRUE),
    break_rate_180d = mean(day180_ret < 0, na.rm = TRUE)
  )

summary_ex_mega <- deals_clean %>%
  filter(!is_mega_ipo) %>%
  group_by(top_cornerstone_type) %>%
  summarise(
    sample = "Excl. Mega IPOs",
    n = n(),
    median_alpha_180d = median(alpha_180d, na.rm = TRUE),
    break_rate_180d = mean(day180_ret < 0, na.rm = TRUE)
  )

final_table <- bind_rows(summary_all, summary_ex_mega)
write_csv(final_table, "outputs/cornerstone_alpha_summary.csv")

# 6. 生成一张能直接放进 README 的对比图
p <- ggplot(final_table, aes(x = reorder(top_cornerstone_type, median_alpha_180d),
                             y = median_alpha_180d * 100, fill = sample)) +
  geom_col(position = "dodge") +
  coord_flip() +
  labs(
    title = "HK IPO 180-Day Median Alpha by Cornerstone Type",
    subtitle = "Comparing full sample vs. excluding mega-IPOs (>= HK$10B)",
    x = "Cornerstone Investor Category",
    y = "Median Alpha vs. HSI (%)",
    fill = "Robustness Check"
  ) +
  theme_minimal(base_size = 12)

ggsave("outputs/cornerstone_alpha_chart.png", p, width = 8, height = 5, dpi = 300)