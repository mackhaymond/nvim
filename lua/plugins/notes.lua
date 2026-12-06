-- notes.nvim (local, ~/code/projects/typst-notes/nvim): pdfpane shows the course book for lectures,
-- :Lecture / :Course pickers, :LectureNew, and require("notes").open() for agents.
local dir = vim.fn.expand("~/code/projects/typst-notes/nvim")
return {
    {
        dir = dir,
        name = "notes.nvim",
        main = "notes",
        cond = function() return vim.uv.fs_stat(dir) ~= nil end, -- absent on the SEAS servers
        dependencies = { "folke/snacks.nvim" },
        event = "VeryLazy",
        cmd = { "Lecture", "Course", "LectureNew" },
        opts = {
            root = "~/Desktop/notes",
            keys = {
                lectures = "<leader>nl", -- Notes: lectures
                new_lecture = "<leader>nn", -- Notes: new lecture
                courses = "<leader>nc", -- Notes: courses
            },
            -- ;;…;; expander (daemon: expander/daemon.py, contract: expander/PROTOCOL.md)
            expand = {
                enabled = true,
                keys = {
                    fire = "<leader>me", -- fire marker (accepts if its block is staged)
                    fire_insert = { "<C-g><C-e>", "<C-g>e" }, -- <C-;> can't pass tmux (extended-keys off)
                    accept = "<leader>my", -- <leader>ma is harper's toggle
                    reject = "<leader>mr", -- reject staged / cancel running / dismiss ✗
                    jobs = "<leader>ml", -- job list; alternatives on an applied expansion
                    answer = "<leader>mq",
                },
            },
        },
    },
}
