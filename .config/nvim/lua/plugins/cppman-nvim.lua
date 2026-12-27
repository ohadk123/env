return {
	"madskjeldgaard/cppman.nvim",
	lazy = false,
    dependencies = { "MunifTanjim/nui.nvim" },
	config = function ()
		local cppman = require("cppman")
		cppman.setup()
	end
}
