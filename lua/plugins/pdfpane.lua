-- Writing keys: <leader>m, buffer-local in markdown / typst / tex
--
--   key    markdown               typst                  tex
--   mv     PDF pane toggle        PDF pane toggle        PDF pane toggle
--   ms     PDF pane: go to the page at the cursor        (all three)
--   mf     PDF pane: follow the cursor on/off            (all three)
--   mj mk  PDF pane: next / previous page                (all three)
--   mi     PDF pane: go into it (its own keys; C-h/Esc back). Also C-l at the right edge
--   mp     browser preview        browser preview        PDF in Skim
--          MarkdownPreviewToggle  TypstPreviewToggle     VimtexView
--   mr     render in buffer       -                      -
--   mc     -                      -                      compile on/off (VimtexCompile)
--   ma     grammar/spelling diagnostics on/off (harper-ls)  (all three)
--   gw     format: prettier       tinymist (typstyle)    texlab (latexindent)
--   z=     harper's fixes, add to dictionary, ignore (+ marksman's TOC actions)
--   (gc stays vim's comment operator, gw/gq reflow where nothing formats: text, gitcommit)
--
-- Where they're set: mv ms mf mj mk here; mp mr in markdown_preview.lua;
-- mp in typst.lua; mp mc in latex.lua; ma z= gw in lsp_setup.lua (LspAttach).
--
-- Live PDF in a tmux pane on the right (sixel) for Typst and LaTeX.
-- Typst compiles through tinymist (live as you type, unsaved edits included);
-- LaTeX through vimtex's latexmk. typst-preview.nvim and vimtex's Skim (\lv)
-- still work; pdfpane mutes Skim's auto-open while it's up.
-- Sync: the pane follows the cursor (synctex / tinymist), and clicking the page
-- jumps the editor to that source line.
-- Multi-file Typst: `:let b:pdfpane_main = 'main.typ'` (or g:) in the chapter.
-- Markdown renders through typst + cmarker (live, unsaved edits included).
local ft = { "typst", "tex", "markdown" }

return {
    {
        dir = "~/projects/nvim_dev/pdfpane.nvim",
        name = "pdfpane.nvim",
        ft = ft,
        cmd = "PdfPane",
        keys = {
            { "<leader>mv", "<cmd>PdfPane<cr>",      ft = ft, desc = "PDF pane: toggle (live)" },
            { "<leader>ms", "<cmd>PdfPane sync<cr>", ft = ft, desc = "PDF pane: page at cursor" },
            { "<leader>mf", "<cmd>PdfPane follow<cr>", ft = ft, desc = "PDF pane: toggle follow cursor" },
            { "<leader>mj", "<cmd>PdfPane next<cr>", ft = ft, desc = "PDF pane: next page" },
            { "<leader>mk", "<cmd>PdfPane prev<cr>", ft = ft, desc = "PDF pane: previous page" },
            { "<leader>mi", "<cmd>PdfPane focus<cr>", ft = ft, desc = "PDF pane: go into it (its own keys)" },
        },
        opts = {},
    },
}
