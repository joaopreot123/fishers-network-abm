library(tidyverse)
library(dplyr)
library(stringr)
library(janitor)
library(ggplot2)

file_path <- "/Users/joaopreto/Desktop/R/Fishers_network_results.3.csv"


df <- utils::read.csv(
  file   = file_path,
  skip   = 6,
  header = TRUE,
  stringsAsFactors = FALSE,
  check.names = TRUE
)

df <- df %>% clean_names()

print(names(df))

df <- df %>% rename(
  fishers       = "number_of_fishers",
  connections   = "connections_per_fisher",
  success_flag  = "ifelse_value_sustainability_achieved_1_0",
  time_to_succ  = "ticks_when_achieved"
)

df %>% 
  group_by(fishers, connections) %>% 
  summarise(
    success_rate = mean(success_flag),
    n_runs       = n()
  ) %>% 
  arrange(fishers, connections) %>% 
  print(n=Inf)

ci_df <- df %>%
  group_by(connections) %>%
  summarise(
    p    = mean(success_flag),
    n    = n(),
    se   = sqrt(p*(1-p)/n),
    lower = p - 1.96*se,
    upper = p + 1.96*se
  )

ggplot(ci_df, aes(x=connections, y=p)) +
  geom_point() +
  geom_errorbar(aes(ymin=lower, ymax=upper), width=0.1) +
  labs(y="Success rate ±95% CI", x="Connections per fisher") +
  theme_minimal()

mod1 <- glm(success_flag ~ connections, data = df, family = binomial)
summary(mod1)

mod2 <- glm(success_flag ~ connections + I(connections^2),
            data = df, family = binomial)
summary(mod2)


df %>%
  filter(fishers == 10) %>% 
  group_by(connections) %>% 
  summarise(success_rate = mean(success_flag)) %>% 
  ggplot(aes(x = factor(connections), y = success_rate)) +
  geom_col(fill = "steelblue") +
  scale_y_continuous(limits = c(0,1), labels = scales::percent_format(accuracy = 1)) +
  labs(
    title = "Sustainability Success Rate by Network Density\n(10 Fishers Only)",
    x     = "Connections per Fisher",
    y     = "Success Rate"
  ) +
  theme_minimal()