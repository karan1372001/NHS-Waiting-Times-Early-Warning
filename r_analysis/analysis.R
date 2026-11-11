# My R analysis: why do some hospitals have longer waits?
# I'm checking 3 things: poverty, hospital size and staff


# Step 1: load tidyverse (I already installed it, so the install line is turned off with #)
# install.packages("tidyverse")
library(tidyverse)


# Step 2: load my hospital data from Python and the NHS staff file
hosp <- read_csv("data_clean/dashboard_hospitals.csv")

# find the workforce file in data_raw and keep only the columns I need
wf_file <- list.files("data_raw", pattern = "Workforce", recursive = TRUE, full.names = TRUE)[1]
staff <- read_csv(wf_file, col_types = cols(.default = "c")) %>%
  transmute(`Provider Org Code` = `Organisation code`,
            staff_total = parse_number(Total),
            doctors     = parse_number(`HCHS Doctors`),
            nurses      = parse_number(`Nurses & health visitors`))


# Step 3: join both tables using the hospital code
# on_time = % seen within 18 weeks
# size_k = how many patients waiting (in thousands)
# doctors_per_1000 = doctors for every 1000 patients waiting
df <- hosp %>%
  inner_join(staff, by = "Provider Org Code") %>%
  mutate(on_time = pct_within_18 * 100,
         size_k = waiting / 1000,
         doctors_per_1000 = doctors / waiting * 1000) %>%
  filter(!is.na(doctors_per_1000), !is.na(imd_decile))

# check how many hospitals I have with all the data
nrow(df)


# Step 4: check each reason on its own (correlation)
# rho = how strong the link is (-1 to +1)
# p-value under 0.05 = a real link, not just luck
cor.test(df$on_time, df$imd_decile,       method = "spearman", exact = FALSE)   # poverty
cor.test(df$on_time, df$size_k,           method = "spearman", exact = FALSE)   # hospital size
cor.test(df$on_time, df$doctors_per_1000, method = "spearman", exact = FALSE)   # doctors


# Step 5: check all 3 reasons together (regression)
# this shows which reason still matters when I look at all of them at once
model <- lm(on_time ~ imd_decile + log(waiting) + doctors_per_1000, data = df)
summary(model)


# Step 6: make 3 simple charts and save them in r_analysis for my report
# each dot = one NHS hospital, higher dot = more patients seen on time (better)
# red dashed line = NHS target (92% seen within 18 weeks)
my_theme <- theme_minimal(base_size = 13) +
  theme(plot.title = element_text(face = "bold"),
        plot.subtitle = element_text(colour = "grey30"))

target_line <- list(
  geom_hline(yintercept = 92, colour = "red", linetype = "dashed"),
  annotate("text", x = -Inf, y = 92, label = "NHS target: 92%",
           hjust = -0.1, vjust = -0.5, colour = "red", size = 3.5),
  scale_y_continuous(labels = function(x) paste0(x, "%"), limits = c(40, 100))
)

# Chart 1: poverty
p1 <- ggplot(df, aes(imd_decile, on_time)) +
  geom_jitter(width = 0.2, alpha = 0.6, colour = "grey20") +
  geom_smooth(method = "lm", colour = "blue") +
  target_line +
  scale_x_continuous(breaks = 1:10,
                     labels = c("1\nPoorest", 2:9, "10\nRichest")) +
  labs(title = "Do hospitals in poorer areas see fewer patients on time?",
       subtitle = "No – the line is almost flat, so poverty makes little difference",
       x = "How poor the hospital's area is (1 = poorest 10%, 10 = richest 10%)",
       y = "Patients seen within 18 weeks",
       caption = "Each dot = one NHS hospital (141 in total)") +
  my_theme

# Chart 2: hospital size
p2 <- ggplot(df, aes(size_k, on_time)) +
  geom_point(alpha = 0.6, colour = "grey20") +
  geom_smooth(method = "lm", colour = "blue") +
  target_line +
  labs(title = "Do bigger hospitals see fewer patients on time?",
       subtitle = "Yes – the line goes down, so bigger waiting lists mean fewer patients seen on time",
       x = "Size of the hospital's waiting list (thousands of patients)",
       y = "Patients seen within 18 weeks",
       caption = "Each dot = one NHS hospital (141 in total)") +
  my_theme

# Chart 3: doctors
p3 <- ggplot(df, aes(doctors_per_1000, on_time)) +
  geom_point(alpha = 0.6, colour = "grey20") +
  geom_smooth(method = "lm", colour = "blue") +
  target_line +
  scale_x_log10(breaks = c(5, 10, 20, 50, 100, 200)) +
  labs(title = "Do hospitals with more doctors see more patients on time?",
       subtitle = "Yes – the line goes up, so more doctors per patient means shorter waits",
       x = "Number of doctors for every 1,000 patients waiting",
       y = "Patients seen within 18 weeks",
       caption = "Each dot = one NHS hospital. The bottom axis is stretched so the dots are easier to see.") +
  my_theme

ggsave("r_analysis/poverty_vs_on_time.png", p1, width = 9, height = 6, bg = "white")
ggsave("r_analysis/size_vs_on_time.png",    p2, width = 9, height = 6, bg = "white")
ggsave("r_analysis/doctors_vs_on_time.png", p3, width = 9, height = 6, bg = "white")
p1; p2; p3


# Step 7: show all my results together at the end so they are easy to read
# rho = how strong the link is, p_value under 0.05 = real link
results <- tibble(
  reason = c("Poverty", "Hospital size", "Doctors per patient"),
  test = list(
    cor.test(df$on_time, df$imd_decile,       method = "spearman", exact = FALSE),
    cor.test(df$on_time, df$size_k,           method = "spearman", exact = FALSE),
    cor.test(df$on_time, df$doctors_per_1000, method = "spearman", exact = FALSE))
) %>%
  mutate(rho = round(map_dbl(test, ~ .x$estimate), 2),
         p_value = signif(map_dbl(test, ~ .x$p.value), 2)) %>%
  select(-test)
print(results)

# regression results: estimate = effect, p.value under 0.05 = real effect
broom::tidy(model) %>% mutate(across(where(is.numeric), ~ signif(.x, 3)))

# R-squared = how much of the difference between hospitals my 3 reasons explain (0 to 1)
summary(model)$r.squared