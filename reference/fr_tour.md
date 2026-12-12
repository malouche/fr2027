# A quick tour of the package

Shows the main features one after the other: the race at a glance, a
comparison of candidates, charts, and a scenario. Each step prints the
line of code it runs, so you can reuse it on the real data.

## Usage

``` r
fr_tour(pause = interactive(), lang = NULL)
```

## Arguments

- pause:

  Wait for Enter between steps (type `q` to stop). `TRUE` in an
  interactive session.

- lang:

  `"fr"` or `"en"` for this tour only; `NULL` uses the current language
  ([`fr_language()`](https://malouche.github.io/fr2027/reference/fr_language.md)).

## Value

Nothing (called for what it shows).

## Details

If the real data are already on your computer
([`fr_update()`](https://malouche.github.io/fr2027/reference/fr_update.md)),
the tour uses them, so you see the real candidates. Otherwise it runs on
a temporary copy of the fictional demo data. Either way, your data and
the folder they are kept in
([`fr_data_dir()`](https://malouche.github.io/fr2027/reference/fr_data_dir.md))
are left exactly as they were.

## Examples

``` r
fr_tour(pause = FALSE)
#> A quick tour of fr2027, on fictional demo data (your own data are not touched).
#> 
#> ======================================================================
#> Step 1 of 6: the race at a glance
#> > fr_snapshot()
#> 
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
#> 
#> ======================================================================
#> Step 2 of 6: compare the two leading candidates (names, short names or identifiers all work)
#> > fr_compare(c("cand_a", "cand_b"))
#> 
#> !! DEMO DATA: fictional candidates and polls, not real results.
#> Comparing A and B
#> 
#> Today: poll average on 30 November 2026 (90% interval), change over 30 days
#> ---------------------------------------------------------------------------
#>   candidate  poll average  90% interval  change
#>   A          26.0%         23.9 to 28.1  +0.8  
#>   B          19.0%         17.3 to 20.7  -0.4  
#> 
#> Polls of the last 30 days
#> -------------------------
#>   candidate  polls  poll average  min-max  latest poll                           
#>   A          10     24.8%         22-27    24% (Epsilon Survey, 28 November 2026)
#>   B          10     19.2%         17-21    19% (Epsilon Survey, 28 November 2026)
#> 
#> Election day (18 April 2027), according to the polls
#> ----------------------------------------------------
#>   candidate  first round  90% interval  first  run-off  elected
#>   A          25.6%        17.7 to 34.9  70%    92%      37%    
#>   B          18.9%        12.9 to 26.0  18%    60%      43%    
#> 
#> Who finishes ahead in the first round?
#> --------------------------------------
#>   A ahead of B: 80% of simulations; gap +6.7 points (90%: -6.6 to 20.4). Gap today: +7.0.
#> 
#> If they meet in the run-off
#> ---------------------------
#>   A vs B: chance of this run-off 52%; B wins with probability 72% (polls: 51.5%, 90%: 50.0 to 53.0).
#> 
#> Model estimates, not certainties. Chart: plot(x). Tables: x$today, x$polls, x$forecast, x$head_to_head, x$runoff.
#> 
#> ======================================================================
#> Step 3 of 6: a chart ready to publish: the chance of being elected
#> > fr_plot_forecast("win")
#> 

#> 
#> ======================================================================
#> Step 4 of 6: the polls and their average
#> > fr_plot_polls(c("cand_a", "cand_b", "cand_c"))
#> 

#> 
#> ======================================================================
#> Step 5 of 6: a scenario: what if the third candidate did not run?
#> > fr_scenario(drop = "cand_c")
#> 
#> !! DEMO DATA: fictional candidates and polls, not real results.
#> Chance of being elected: baseline and scenario
#>   fr_scenario(drop = "cand_c")
#>   Data as of 30 November 2026; 1000/1000 simulations
#> 
#>   candidate  first round  run-off  elected - baseline  elected - scenario  change
#>   B          23.0%        93%      43%                 67%                 +24   
#>   A          31.1%        98%      37%                 28%                 -9    
#>   D          14.7%        9%       2%                  5%                  +3    
#> 
#> A scenario re-allocates simulated first-round votes; it is not a new model fit.
#> 
#> ======================================================================
#> Step 6 of 6: the same scenario as a chart
#> > plot(fr_scenario(drop = "cand_c"))
#> 

#> 
#> ======================================================================
#> That's the tour. Next:
#>   fr_update()                     get the real data
#>   fr_language("fr")               switch to French
#>   fr_export(x, "file.csv")        save a result, with the credit note
#>   fr_cite()                       how to cite the data
#>   vignette("fr2027")              the full guide
fr_tour(pause = FALSE, lang = "fr")
#> Visite guidée de fr2027, sur des données fictives (vos propres données ne sont pas modifiées).
#> 
#> ======================================================================
#> Étape 1 sur 6 : la course en bref
#> > fr_snapshot()
#> 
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
#> 
#> ======================================================================
#> Étape 2 sur 6 : comparer les deux candidats en tête (noms, noms courts ou identifiants)
#> > fr_compare(c("cand_a", "cand_b"))
#> 
#> !! DONNÉES DE DÉMONSTRATION : candidats et sondages fictifs, pas de vrais résultats.
#> Comparaison : A et B
#> 
#> Aujourd'hui : moyenne des sondages au 30 novembre 2026 (intervalle à 90 %), variation sur 30 jours
#> ------------------------------------------------------------------------------
#>   candidat  moyenne  intervalle 90 %  variation
#>   A         26,0 %   23,9 à 28,1      +0,8     
#>   B         19,0 %   17,3 à 20,7      -0,4     
#> 
#> Sondages des 30 derniers jours
#> ------------------------------
#>   candidat  sondages  moyenne  min-max  dernier sondage                        
#>   A         10        24,8 %   22-27    24 % (Epsilon Survey, 28 novembre 2026)
#>   B         10        19,2 %   17-21    19 % (Epsilon Survey, 28 novembre 2026)
#> 
#> Jour du vote (18 avril 2027), selon les sondages
#> ------------------------------------------------
#>   candidat  1er tour  intervalle 90 %  en tête  qualifié  élu 
#>   A         25,6 %    17,7 à 34,9      70 %     92 %      37 %
#>   B         18,9 %    12,9 à 26,0      18 %     60 %      43 %
#> 
#> Qui arrive devant au premier tour ?
#> -----------------------------------
#>   A devant B : 80 % des simulations ; écart +6,7 points (90 % : -6,6 à 20,4). Écart aujourd'hui : +7,0.
#> 
#> S'ils se retrouvent au second tour
#> ----------------------------------
#>   A contre B : probabilité de ce duel 52 % ; B l'emporte avec une probabilité de 72 % (sondages : 51,5 %, 90 % : 50,0 à 53,0).
#> 
#> Estimations d'un modèle, pas des certitudes. Graphique : plot(x). Tableaux : x$today, x$polls, x$forecast, x$head_to_head, x$runoff.
#> 
#> ======================================================================
#> Étape 3 sur 6 : un graphique prêt à publier : la probabilité d'être élu
#> > fr_plot_forecast("win")
#> 

#> 
#> ======================================================================
#> Étape 4 sur 6 : les sondages et leur moyenne
#> > fr_plot_polls(c("cand_a", "cand_b", "cand_c"))
#> 

#> 
#> ======================================================================
#> Étape 5 sur 6 : un scénario : et si le troisième candidat ne se présentait pas ?
#> > fr_scenario(drop = "cand_c")
#> 
#> !! DONNÉES DE DÉMONSTRATION : candidats et sondages fictifs, pas de vrais résultats.
#> Probabilité d'être élu : référence et scénario
#>   fr_scenario(drop = "cand_c")
#>   Données au 30 novembre 2026 ; 1000/1000 simulations
#> 
#>   candidat  1er tour  qualifié  élu - référence  élu - scénario  variation
#>   B         23,0 %    93 %      43 %             67 %            +24      
#>   A         31,1 %    98 %      37 %             28 %            -9       
#>   D         14,7 %    9 %       2 %              5 %             +3       
#> 
#> Un scénario redistribue des voix simulées au premier tour ; ce n'est pas un nouveau modèle.
#> 
#> ======================================================================
#> Étape 6 sur 6 : le même scénario en graphique
#> > plot(fr_scenario(drop = "cand_c"))
#> 

#> 
#> ======================================================================
#> Fin de la visite. Ensuite :
#>   fr_update()                     récupérer les vraies données
#>   fr_language("en")               passer à l'anglais
#>   fr_export(x, "fichier.csv")     enregistrer un résultat, avec la mention des sources
#>   fr_cite()                       comment citer les données
#>   vignette("fr2027-fr")           le guide complet en français
```
