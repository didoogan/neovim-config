-- C/C++ for PlatformIO (ESP32) projects, on top of the lang.clangd extra
local toolchain_bin = vim.fn.expand("~/.platformio/packages/toolchain-xtensa-esp-elf/bin")

return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        clangd = {
          -- nearest platformio.ini wins, so every project in the monorepo is its own clangd root
          root_markers = { "platformio.ini", "compile_commands.json", ".git" },
          cmd = {
            "clangd",
            "--background-index",
            "--header-insertion=iwyu",
            "--completion-style=detailed",
            "--function-arg-placeholders",
            "--fallback-style=llvm",
            -- lets clangd ask the Xtensa GCC for its system include paths
            "--query-driver=" .. toolchain_bin .. "/*",
          },
        },
      },
    },
  },
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        c = { "clang-format" },
        cpp = { "clang-format" },
      },
    },
  },
}
