-- ================================================================================================
-- TITLE : render-markdown.nvim
-- ABOUT : Renders markdown (headings, tables, code blocks, checkboxes) inside the buffer.
-- LINKS :
--   > github : https://github.com/MeanderingProgrammer/render-markdown.nvim
-- ================================================================================================

return {
    "MeanderingProgrammer/render-markdown.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    ft = "markdown",
    keys = {
        { "<leader>tm", "<Cmd>RenderMarkdown buf_toggle<CR>", ft = "markdown", desc = "[M]arkdown rendering" },
    },
    opts = {
        -- keep the cursor line rendered in normal mode; insert mode still shows raw text
        anti_conceal = { enabled = false },
        win_options = { concealcursor = { rendered = "nc" } },
    },
}
