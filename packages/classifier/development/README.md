# Development

Code for developing the classifier, e.g. training, evaluation and experiments. It is not part of the image that runs in Azure.

Add a library which is only needed here:

```shell
uv add --package classifier --dev <library>
```

Run a script:

```shell
uv run --package classifier packages/classifier/development/<script>.py
```
