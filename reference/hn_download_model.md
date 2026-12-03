# Download `harnet` Pretrained Weights

Downloads only the checkpoint file for one model (17-42 MB) rather than
the whole repository, and checks its MD5 sum.

## Usage

``` r
hn_download_model(
  model_path = file.path(tempdir(), hn_model_filename(epoch_len)),
  epoch_len = 30,
  ref = hn_hub_ref(),
  check_md5 = TRUE,
  ...
)

hn_model_filename(epoch_len = 30)
```

## Arguments

- model_path:

  path to save the checkpoint to.

- epoch_len:

  length of the window, in seconds: 30, 10 or 5, for `harnet30`,
  `harnet10` and `harnet5`. The models take 30 Hz data, i.e. 900, 300 or
  150 samples per axis.

- ref:

  tag, branch or commit of the `ssl-wearables` repository.

- check_md5:

  check the MD5 sum of the downloaded file.

- ...:

  additional arguments passed to
  [`curl::curl_download()`](https://rdrr.io/pkg/curl/man/curl_download.html)

## Value

`hn_download_model` returns the path of the checkpoint;
`hn_model_filename` returns the checkpoint's file name in the
repository.
