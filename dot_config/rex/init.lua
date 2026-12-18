-- Rex config, managed by chezmoi. Worktree pickers: https://github.com/haxybaxy/rex-worktrunk
require("rex-worktrunk").setup{ base = "@" }
rex.bind("ctrl+space>g", "worktree")
rex.bind("ctrl+space>d", "worktree_remove")
