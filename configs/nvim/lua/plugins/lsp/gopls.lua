return {
    cmd = { "golance" },
	filetypes = { "go", "gotmpl", "gomod", "gowork" },
	settings = {
		gopls = {
			hints = {
				assignVariableTypes = true,
				compositeLiteralFields = true,
				compositeLiteralTypes = true,
				constantValues = true,
				functionTypeParameters = true,
				parameterNames = true,
				rangeVariableTypes = true,
			},
            buildFlags = {
                "-tags=e2e",
            },
		},
	},
}
