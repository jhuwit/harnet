# Default `ssl-wearables` Repository and Version

The models are loaded with `torch.hub` from the
<https://github.com/OxWearables/ssl-wearables> repository at tag
`v1.0.0`, the same tag the `actinet`, `asleep` and `stepcount` Python
packages use, so the `torch.hub` cache can be shared with them. Its
weights and `hubconf.py` are identical to the latest commit.

## Usage

``` r
hn_hub_repo()

hn_hub_ref()
```

## Value

A character string

## Examples

``` r
hn_hub_repo()
#> [1] "OxWearables/ssl-wearables"
hn_hub_ref()
#> [1] "v1.0.0"
```
