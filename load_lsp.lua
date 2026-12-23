vim.api.nvim_create_autocmd("FileType", {
	pattern = "markdown",
	callback = function()
		vim.lsp.start({
			name = "educatinalsp",
			cmd = { "/home/edusk/Projects/educationalsp/educationalsp" },
		})
	end,
})
