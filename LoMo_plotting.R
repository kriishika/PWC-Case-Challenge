library(dplyr)
library(ggplot2)
library(scales)
library(plotly)
library(leaflet)
library(sf)
setwd('/Users/krishika/Desktop/data-analytics-case-study-dataset 2')
category_summary <- read.csv("category_summary.csv")
category_monthly <- read.csv("category_monthly.csv")
state_category_summary <- read.csv("state_category_summary.csv")

# Aggregate total revenue per month (all categories)
monthly_revenue <- aggregate(revenue ~ year_month, data = category_monthly, sum)

# Convert year_month to Date for plotting
monthly_revenue$year_month <- as.Date(paste0(monthly_revenue$year_month, "-01"))

ggplot(monthly_revenue, aes(x = year_month, y = revenue)) +
  geom_line(color = "steelblue", size = 1.2) +
  geom_point(color = "steelblue", size = 2) +
  scale_x_date(date_breaks = "1 month", date_labels = "%b %Y") +
  scale_y_continuous(labels = scales::dollar) +
  labs(title = "Total Revenue Growth per Month",
       x = "Month",
       y = "Revenue") +
  theme_minimal(base_size = 14) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))

top10_rev <- category_summary %>%
  arrange(desc(total_revenue)) %>%
  slice_head(n = 10)
ggplot(top10_rev,
       aes(x = reorder(category, total_revenue),
           y = total_revenue)) +
  geom_col(fill = "#2C7FB8") +
  geom_text(aes(label = percent(market_share)),
            hjust = -0.1,
            size = 4) +
  coord_flip() +
  scale_y_continuous(labels = dollar_format()) +
  labs(title = "Top 10 Categories by Revenue",
       x = "",
       y = "Revenue") +
  theme_minimal(base_size = 14)
top10_orders <- category_summary %>%
  arrange(desc(total_orders)) %>%
  slice_head(n = 10)

ggplot(top10_orders,
       aes(x = reorder(category, total_orders),
           y = total_orders)) +
  geom_col(fill = "#41B6C4") +
  geom_text(aes(label = total_orders),
            hjust = -0.1,
            size = 4) +
  coord_flip() +
  labs(title = "Top 10 Categories by Orders",
       x = "",
       y = "Number of Orders") +
  theme_minimal(base_size = 14)


category_monthly$year_month <- as.Date(paste0(category_monthly$year_month, "-01"))

monthly_top10 <- category_monthly %>%
  filter(category %in% top10_rev$category)
p <- ggplot(monthly_top10,
            aes(x = year_month,
                y = revenue,
                color = category)) +
  geom_line(size = 1) +
  scale_y_continuous(labels = dollar_format()) +
  labs(title = "Monthly Revenue Trend - Top 10 Categories",
       x = "Month",
       y = "Revenue") +
  theme_minimal(base_size = 14)

ggplotly(p)

# Compute revenue growth per category
category_growth <- category_monthly %>%
  group_by(category) %>%
  summarise(
    total_revenue = sum(revenue),
    growth_rate = (last(revenue) - first(revenue)) / first(revenue)
  )

# Determine median thresholds for quadrants
median_rev <- median(category_growth$total_revenue)
median_growth <- median(category_growth$growth_rate)

ggplot(category_growth, aes(x = growth_rate, y = total_revenue, label = category)) +
  geom_point(size = 5, color = "lightblue") +
  geom_text(vjust = -0.5, size = 3) +
  geom_hline(yintercept = median_rev, linetype = "dashed") +
  geom_vline(xintercept = median_growth, linetype = "dashed") +
  labs(title = "Category Performance Matrix",
       x = "Growth Rate",
       y = "Revenue") +
  theme_minimal(base_size = 14)


# Aggregate revenue per state
state_summary <- aggregate(total_revenue ~ customer_state, data = state_category_summary, sum)
state_summary <- state_summary[order(-state_summary$total_revenue), ]

ggplot(state_summary, aes(x = reorder(customer_state, total_revenue), y = total_revenue)) +
  geom_col(fill = "steelblue") +
  coord_flip() +
  labs(title = "Revenue by State (Thailand)",
       x = "State",
       y = "Revenue") +
  theme_minimal(base_size = 14)
# Keep only top 10 states
top10_states <- state_summary[order(-state_summary$total_revenue), ][1:10, ]

# Bar chart for top 10 states
ggplot(top10_states, aes(x = reorder(customer_state, total_revenue), y = total_revenue)) +
  geom_col(fill = "steelblue") +
  coord_flip() +
  labs(title = "Top 10 States by Revenue",
       x = "State",
       y = "Revenue") +
  theme_minimal(base_size = 14)

