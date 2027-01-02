# Momentum: who is rising, who is falling, and how fast

Reads the direction and the speed of the poll average over the last two
weeks, with the uncertainty: the speed in points per week, the chance
that the candidate is really rising, whether the chances of qualifying
or winning are moving faster than usual, how the poll average changed
over 7, 14 and 30 days, and whether the order of two neighbouring
candidates could still change before the election.

## Usage

``` r
fr_trend(candidate = NULL, n = 10)

# S3 method for class 'fr_trend'
plot(x, ...)
```

## Arguments

- candidate:

  Optional candidates (identifiers, names or short names). The default
  keeps the `n` highest in the poll average. Speed and order are
  computed for the reference line-up only; a candidate whom only some
  polls include appears in the table of changes, with a note.

- n:

  How many candidates to keep when `candidate` is not given. The one
  whose poll average rose most in 30 days is always kept.

- x:

  A `fr_trend` object.

- ...:

  Ignored.

## Value

An object of class `fr_trend`: a list with the data frames `speed`,
`chances`, `switch` and `changes`. It prints as a short report and has a
[`plot()`](https://rdrr.io/r/graphics/plot.default.html) method.

## Details

Derived from the published polls only. A "clear" move is one that goes
beyond the polling noise; most week-to-week moves are not.

## Examples

``` r
old <- options(fr2027.cache = tempfile("fr2027_"))
fr_update(fr_demo(), quiet = TRUE)
fr_trend()
#> !! DEMO DATA: fictional candidates and polls, not real results.
#> Momentum: who is moving, and how fast
#> 
#> Change in the poll average, in points (* = clear, beyond the noise)
#> -------------------------------------------------------------------
#>   candidate  7 days  14 days  30 days
#>   A          +0.3    +0.4     +0.8   
#>   B          0.0     -0.3     -0.4   
#>   C          0.0     -0.1     -0.5   
#>   D          0.0     0.0      +0.3   
#>   E          -0.1    -0.1     -0.1   
#>   F          0.0     -0.1     0.0    
#>   G          -0.2    +0.1     -0.2   
#>   H          0.0     0.0      0.0    
#>   I          0.0     +0.1     +0.1   
#>   J          +0.1    -0.1     +0.1   
#> 
#> Speed over the last 14 days, up to 25 November 2026
#> ---------------------------------------------------
#>   candidate  Now    Speed (points/week)  90% interval   Chance it is rising
#>   A          26.0%  +0.20                -1.23 to 1.64  59%                
#>   B          19.0%  -0.14                -1.34 to 1.06  42%                
#>   C          17.0%  -0.07                -1.21 to 1.06  46%                
#>   D          12.0%  0.00                 -0.98 to 0.97  50%                
#>   E          7.0%   -0.04                -0.85 to 0.77  47%                
#>   F          5.0%   -0.04                -0.78 to 0.70  47%                
#>   G          4.0%   +0.05                -0.66 to 0.75  54%                
#>   H          3.0%   -0.01                -0.68 to 0.66  49%                
#>   I          2.0%   +0.04                -0.60 to 0.68  54%                
#>   J          1.0%   -0.08                -0.69 to 0.53  42%                
#> 
#> Chances that are moving faster than usual
#> -----------------------------------------
#>   candidate  Chance of             Chance now  Pace
#>   F          reaching the run-off  0%          fast
#>   G          reaching the run-off  0%          fast
#>   H          reaching the run-off  0%          fast
#>   J          reaching the run-off  0%          fast
#>   B          being elected         43%         fast
#>   D          being elected         2%          fast
#>   J          being elected         0%          fast
#> 
#> Could the order change before the election?
#> -------------------------------------------
#> A leads B by 7.0 points: <1% chance B ends ahead; the gap is not closing
#> B leads C by 2.0 points: 24% chance C ends ahead; at the current pace, caught in about 58 weeks
#> C leads D by 5.0 points: 4% chance D ends ahead; at the current pace, caught in about 143 weeks
#> D leads E by 5.0 points: 4% chance E ends ahead; the gap is not closing
#> 
#> Plot it: plot(x).
fr_trend(c("cand_a", "cand_b"))
#> !! DEMO DATA: fictional candidates and polls, not real results.
#> Momentum: who is moving, and how fast
#> 
#> Change in the poll average, in points (* = clear, beyond the noise)
#> -------------------------------------------------------------------
#>   candidate  7 days  14 days  30 days
#>   A          +0.3    +0.4     +0.8   
#>   B          0.0     -0.3     -0.4   
#> 
#> Speed over the last 14 days, up to 25 November 2026
#> ---------------------------------------------------
#>   candidate  Now    Speed (points/week)  90% interval   Chance it is rising
#>   A          26.0%  +0.20                -1.23 to 1.64  59%                
#>   B          19.0%  -0.14                -1.34 to 1.06  42%                
#> 
#> Chances that are moving faster than usual
#> -----------------------------------------
#>   candidate  Chance of      Chance now  Pace
#>   B          being elected  43%         fast
#> 
#> Could the order change before the election?
#> -------------------------------------------
#> A leads B by 7.0 points: <1% chance B ends ahead; the gap is not closing
#> 
#> Plot it: plot(x).
options(old)
```
