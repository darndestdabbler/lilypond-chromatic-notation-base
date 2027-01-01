# The LilyPond export: where its specification is

The `.ly` file that the Chromatic Notation Configurator writes and this
engine reads is specified in one document, in the Configurator's
repository:

**<https://github.com/darndestdabbler/chromatic-notation-configurator/blob/main/docs/CNB-LY-EXPORT-SPEC.md>**

The version 1.2 that was kept here is part of that document, whose change
log goes on from it.

What the engine reads, setting by setting, is the engine's own account, in
the [README](../README.md): its
[Configuration Model](../README.md#configuration-model),
[Registration API](../README.md#registration-api) and
[Engine Settings](../README.md#engine-settings). Where the two disagree
about what a setting does, the README is right about the engine, and the
other document about what an export holds.
