# Development

Code for developing the classifier for metro compressors, e.g. training, evaluation and experiments. It is not part of the image that runs in Azure.

Add a library which is only needed here:

```shell
uv add --package metro-compressor-classifier --dev <library>
```

Run a script:

```shell
uv run --package metro-compressor-classifier packages/metro-compressor-classifier/development/<script>.py
```
