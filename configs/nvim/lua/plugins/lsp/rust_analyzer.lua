return {
	settings = {
		["rust-analyzer"] = {
			checkOnSave = true,
			cargo = {
				loadOutDirsFromCheck = true,
			},
			rustc = {
				source = "discover",
			},
			inlayHints = {
				bindingModeHints = {
					enable = true,
				},
				chainingHints = {
					enable = true,
				},
				closingBraceHints = {
					enable = true,
				},
				closureCaptureHints = {
					enable = true,
				},
				genericParameterHints = {
					const = {
						enable = true,
					},
					lifetime = {
						enable = true,
					},
					type = {
						enable = true,
					},
				},
			},
		},
	},
}
