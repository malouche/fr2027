# Choose the language of the package: French or English

Printed results, chart titles and labels, and messages follow this
setting. The data frames the functions return keep the same column names
in both languages, so code written in one language runs in the other.

## Usage

``` r
fr_language(lang = NULL)
```

## Arguments

- lang:

  `"fr"` (français) or `"en"` (English). `NULL` returns the current
  language without changing it.

## Value

The current language code (`"fr"` or `"en"`); when `lang` is given, the
previous one, invisibly.

## Details

Without a call, the language comes from `options(fr2027.lang)`, then the
`FR2027_LANG` environment variable, then the language of your R session
(French if it starts with `fr`), and English otherwise.

## Examples

``` r
old <- fr_language("fr")
fr_language()
#> [1] "fr"
fr_language(old)
```
