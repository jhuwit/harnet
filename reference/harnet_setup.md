# Check the Python Modules for `harnet`

Check the Python Modules for `harnet`

## Usage

``` r
have_harnet()

harnet_check()

harnet_versions()
```

## Value

`have_harnet` and `harnet_check` return a logical value: whether
`torch`, `actipy`, `pandas`, `numpy` and `scipy` are available (and, for
`harnet_check`, the `harnet` pipeline can be imported).
`harnet_versions` returns the versions of these modules.

## Examples

``` r
# \donttest{
  if (harnet_check()) {
     harnet_versions()
  }
#>    torch   actipy   pandas    numpy    scipy 
#> "2.15.0"  "3.8.3"  "3.1.2"  "2.5.5" "1.18.1" 
# }
```
