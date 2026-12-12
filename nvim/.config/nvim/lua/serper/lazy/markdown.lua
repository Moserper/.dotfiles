return {
    {
        -- Markdown preview in the browser, Mermaid included.
        -- Built with npm so it runs on node: the prebuilt
        -- markdown-preview-macos-arm64 binary is killed by macOS (bad signature).
        "iamcco/markdown-preview.nvim",
        cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
        ft = { "markdown" },
        build = "cd app && npm install",
        keys = {
            { "<leader>mp", "<cmd>MarkdownPreviewToggle<cr>", ft = "markdown", desc = "Markdown preview" },
        },
    },
}
