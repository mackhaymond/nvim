-- notes.nvim (local, ~/Desktop/notes/nvim): pdfpane shows the course book for lectures,
-- :Lecture / :Course pickers, :LectureNew, and require("notes").open() for agents.
local dir = vim.fn.expand("~/Desktop/notes/nvim")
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
        },
    },
}
