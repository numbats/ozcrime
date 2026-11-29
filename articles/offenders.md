# Offenders in Australia

``` r

library(ozcrime)
library(dplyr)
library(ggplot2)
```

The `offenders` data give the number of people proceeded against by
police each financial year from 2008–09 to 2024–25, by state, sex and
principal offence.

## Offence mix

Summing over states gives Australian totals for each offence. Assaults
(acts intended to cause injury), sexual assault, weapons offences and
offences against justice have all risen, while theft, public order and
property damage offenders have fallen sharply. Drug offenders peaked in
2015–16 and have since dropped by more than 40%. Miscellaneous offences
spiked in 2020–21 and 2021–22, when breaches of COVID-19 public health
orders were counted there. The fall in theft in 2013–14 and 2014–15 is
an artefact: fare evasion was counted as theft until it was split out
(from 2013–14 in New South Wales and 2014–15 in Victoria, Queensland and
South Australia). Theft and fare evasion together kept rising over those
years.

``` r

aus <- offenders |>
  filter(sex == "Persons", !offence %in% c("Total", "Fare evasion")) |>
  summarise(number = sum(number, na.rm = TRUE), .by = c(year, offence))
ggplot(aus, aes(year, number / 1000)) +
  geom_line() +
  facet_wrap(
    ~offence,
    scales = "free_y",
    ncol = 3,
    labeller = label_wrap_gen(25)
  ) +
  labs(x = "Financial year (starting)", y = "Offenders ('000)") +
  theme(strip.text = element_text(size = 7))
```

![](offenders_files/figure-html/offence-trends-1.png)

## An ageing offender population

The `offenders_age` data show that offending rates among people aged
10–24 have roughly halved since 2008–09, while rates among people over
40 have risen. For males, the sharp peak at ages 18–19 has flattened
into a broad plateau across ages 15–44.

``` r

offenders_age |>
  filter(sex != "Persons", age != "Total") |>
  ggplot(aes(age, rate, group = year, colour = year)) +
  geom_line() +
  facet_wrap(~sex) +
  scale_colour_viridis_c(name = "Year") +
  labs(x = "Age group", y = "Offenders per 100,000") +
  theme(axis.text.x = element_text(angle = 90, vjust = 0.5, hjust = 1))
```

![](offenders_files/figure-html/age-profile-1.png)

## States and territories

Offending rates in every state and the ACT were lower in 2024–25 than in
2008–09. The Northern Territory rate has always been the highest and the
ACT rate the lowest. The Northern Territory’s lead over the next highest
jurisdiction has grown from about 1.5 times in 2008–09 to about 3 times
in 2024–25. Several states have breaks in series (see
`show_notes(offenders)`), such as the Northern Territory system change
in 2023–24.

``` r

offenders |>
  filter(sex == "Persons", offence == "Total") |>
  ggplot(aes(year, rate, colour = state)) +
  geom_line() +
  scale_y_log10() +
  labs(
    x = "Financial year (starting)",
    y = "Offenders per 100,000 (log scale)",
    colour = NULL
  )
```

![](offenders_files/figure-html/state-rates-1.png)

## Sex

About three in four offenders are male. In 2024–25, females made up 40%
of theft offenders and 32% of fraud offenders, but only 14% of weapons
offenders and 6% of sexual assault offenders.

``` r

offenders |>
  filter(year == 2024, sex != "Persons", offence != "Fare evasion") |>
  summarise(number = sum(number, na.rm = TRUE), .by = c(offence, sex)) |>
  mutate(share = number / sum(number), .by = offence) |>
  filter(sex == "Females") |>
  ggplot(aes(share, reorder(offence, share))) +
  geom_col() +
  scale_x_continuous(labels = scales::label_percent()) +
  labs(x = "Female share of offenders, 2024–25", y = NULL)
```

![](offenders_files/figure-html/female-share-1.png)
