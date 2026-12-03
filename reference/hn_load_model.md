# Load a `harnet` Model

Loads `harnet5`, `harnet10` or `harnet30` from
<https://github.com/OxWearables/ssl-wearables> with `torch.hub`.

## Usage

``` r
hn_load_model(
  epoch_len = 30,
  class_num = 2,
  pretrained = TRUE,
  checkpoint_path = NULL,
  weights_path = NULL,
  repo_dir = NULL,
  repo = hn_hub_repo(),
  ref = hn_hub_ref(),
  hub_dir = NULL,
  force_reload = FALSE,
  device = NULL,
  trust_repo = TRUE,
  verbose = TRUE
)

hn_model_info(model)
```

## Arguments

- epoch_len:

  length of the window, in seconds: 30, 10 or 5, for `harnet30`,
  `harnet10` and `harnet5`. The models take 30 Hz data, i.e. 900, 300 or
  150 samples per axis.

- class_num:

  number of outputs of the classifier head.

- pretrained:

  load the self-supervised pretrained weights into the feature
  extractor.

- checkpoint_path:

  path to an upstream pretrained checkpoint (`mtl_5_best.mdl`,
  `mtl_best.mdl` or `mtl_30_best.mdl`), e.g. from
  [`hn_download_model()`](https://jhuwit.github.io/harnet/reference/hn_download_model.md),
  used instead of the copy in the repository when `pretrained = TRUE`.

- weights_path:

  path to a PyTorch `state_dict` file (for example, a fine-tuned model)
  loaded after the pretrained weights. Keys starting with `module.`
  (from `DataParallel`) are renamed.

- repo_dir:

  path to a local copy of the `ssl-wearables` repository. If given,
  nothing is downloaded (`torch.hub.load(source = "local")`).

- repo, ref:

  GitHub repository and tag/branch/commit to download with `torch.hub`.
  See
  [`hn_hub_repo()`](https://jhuwit.github.io/harnet/reference/hn_hub_repo.md).

- hub_dir:

  directory for the `torch.hub` cache. If `NULL`, the `torch.hub`
  default is used (`~/.cache/torch/hub` or `TORCH_HOME`).

- force_reload:

  re-download the repository even if it is cached.

- device:

  `torch` device, e.g. `"cpu"`, `"cuda:0"` or `"mps"`. If `NULL`,
  `cuda:0` or `mps` is used if available, otherwise `cpu`.

- trust_repo:

  passed to `torch.hub.load`.

- verbose:

  print messages from `torch.hub`.

- model:

  a model from `hn_load_model()`

## Value

A Python `torch.nn.Module`

## Details

The pretrained weights are for the self-supervised **feature extractor**
only. Upstream, the `classifier` head (two linear layers with
`class_num` outputs) is randomly initialised and must be trained on a
downstream task, so the `logits` from a model without `weights_path` are
not meaningful class predictions; the features are. Use `weights_path`
to load a fine-tuned model.

The `ssl-wearables` code and weights are under the University of Oxford
Academic Use Licence; see
<https://github.com/OxWearables/ssl-wearables/blob/main/LICENSE.md>.

## Examples

``` r
# \donttest{
if (harnet_check()) {
  model = hn_load_model(epoch_len = 30, device = "cpu")
}
# }
```
