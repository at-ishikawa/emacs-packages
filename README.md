# emacs-packages

Small, reusable Emacs packages. Install each one on its own, for example in Doom Emacs:

```elisp
(package! workspace-tabs
  :recipe (:host github :repo "at-ishikawa/emacs-packages"
           :files ("workspace-tabs.el")))
```

| Package | Usage |
| --- | --- |
| `workspace-tabs` | `(workspace-tabs-mode 1)` shows Doom workspaces in the tab bar. |
| `eat-tab-groups` | `(eat-tab-groups-mode 1)` groups eat buffers into Claude sessions and shells. Needs `eat`. |
| `claude-code-extras` | Add `claude-code-extras-keep-transcripts-env` to `claude-code-process-environment-functions`. |
| `mc-vscode` | `(mc-vscode-mode 1)` adds VS Code-style `multiple-cursors` keys. Needs `multiple-cursors`. |
| `other-frame-repeat` | Repeat `o` / `O` after `other-frame`. Needs `repeat-mode`. |

Replace the package name and the `:files` entry for the others.

## License

See `LICENSE`.
