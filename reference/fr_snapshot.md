# The race at a glance

A short brief, like the "In short" panel of the project's dashboard:
days to the vote, the forecast for the leading candidates, the most
likely run-off, who moved in the poll average, and how many polls came
out recently. A candidate whom only some polls include is marked with a
star. Printed in the language set by
[`fr_language()`](https://malouche.github.io/fr2027/reference/fr_language.md).

## Usage

``` r
fr_snapshot(n = 10, days = 14)
```

## Arguments

- n:

  Number of candidates to show, by projected first-round share. The one
  whose poll average rose most in 30 days is always shown.

- days:

  Window, in days, for the movers and the recent polls.

## Value

An object of class `fr_snapshot` (a list: `as_of`, `days_left`,
`forecast`, `runoff`, `moves`, `polls`), printed as a brief.

## Examples

``` r
old <- options(fr2027.cache = tempfile("fr2027_"))
fr_update(fr_demo(), quiet = TRUE)     # fictional demo data
fr_snapshot()
#> !! DEMO DATA: fictional candidates and polls, not real results.
#> The 2027 presidential election at a glance - Data as of 30 November 2026
#> First round 18 April 2027 (in 127 days), run-off 2 May 2027.
#> 
#> Forecast for election day, according to the polls (90% interval):
#> -----------------------------------------------------------------
#>   candidate  first round  90% interval  run-off  elected
#>   A          25.6%        17.7 to 34.9  92%      37%    
#>   B          18.9%        12.9 to 26.0  60%      43%    
#>   C          17.2%        11.2 to 24.3  43%      18%    
#>   D          12.1%        7.7 to 17.3   4%       2%     
#>   E          7.1%         4.5 to 10.2   <1%      <1%    
#>   F          5.1%         3.2 to 7.6    0%       0%     
#>   G          4.0%         2.5 to 5.9    0%       0%     
#>   H          3.0%         1.9 to 4.4    0%       0%     
#>   I          2.0%         1.2 to 3.0    0%       0%     
#>   J          1.0%         0.6 to 1.5    0%       0%     
#> 
#> Most likely run-off: A vs B (probability 52%). If it happens, B is favoured (72%).
#> 
#> Poll average, change over the last 14 days:
#> -------------------------------------------
#>   up:   none of 1 point or more
#>   down: none of 1 point or more
#> 
#> 5 poll(s) by 5 institute(s) in the last 14 days (latest: 28 November 2026).
#> 
#> Model estimates, not certainties.
#> More: fr_compare(), fr_plot_forecast(), fr_scenario(). Language: fr_language("fr").
fr_language("fr"); fr_snapshot(); fr_language("en")
#> !! DONNÉES DE DÉMONSTRATION : candidats et sondages fictifs, pas de vrais résultats.
#> La présidentielle 2027 en bref - Données au 30 novembre 2026
#> Premier tour le 18 avril 2027 (dans 127 jours), second tour le 2 mai 2027.
#> 
#> Prévision pour le jour du vote, selon les sondages (intervalle à 90 %) :
#> ------------------------------------------------------------------------
#>   candidat  1er tour  intervalle 90 %  qualifié  élu 
#>   A         25,6 %    17,7 à 34,9      92 %      37 %
#>   B         18,9 %    12,9 à 26,0      60 %      43 %
#>   C         17,2 %    11,2 à 24,3      43 %      18 %
#>   D         12,1 %    7,7 à 17,3       4 %       2 % 
#>   E         7,1 %     4,5 à 10,2       <1 %      <1 %
#>   F         5,1 %     3,2 à 7,6        0 %       0 % 
#>   G         4,0 %     2,5 à 5,9        0 %       0 % 
#>   H         3,0 %     1,9 à 4,4        0 %       0 % 
#>   I         2,0 %     1,2 à 3,0        0 %       0 % 
#>   J         1,0 %     0,6 à 1,5        0 %       0 % 
#> 
#> Second tour le plus probable : A contre B (probabilité 52 %). Dans ce cas, B est favori (72 %).
#> 
#> Moyenne des sondages, variation sur les 14 derniers jours :
#> -----------------------------------------------------------
#>   en hausse : aucune d'au moins 1 point
#>   en baisse : aucune d'au moins 1 point
#> 
#> 5 sondage(s) de 5 institut(s) sur les 14 derniers jours (dernier : 28 novembre 2026).
#> 
#> Estimations d'un modèle, pas des certitudes.
#> Pour aller plus loin : fr_compare(), fr_plot_forecast(), fr_scenario(). Langue : fr_language("en").
options(old)
```
