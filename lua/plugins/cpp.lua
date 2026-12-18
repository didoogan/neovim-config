-- C/C++ for PlatformIO (ESP32) projects, on top of the lang.clangd extra
local toolchain_bin = vim.fn.expand("~/.platformio/packages/toolchain-xtensa-esp-elf/bin")
local pio = vim.fn.expand("~/.platformio/penv/bin/pio")

-- Keeps compile_commands.json up to date in PlatformIO projects only: files with no
-- platformio.ini above them (plain desktop C/C++) are left alone.
local function mtime(path)
  local st = vim.uv.fs_stat(path)
  return st and st.mtime.sec or nil
end

local running = {}

local function ensure_compiledb(buf)
  local file = vim.api.nvim_buf_get_name(buf)
  if file == "" then
    return
  end
  local ini = vim.fs.find("platformio.ini", { upward = true, path = vim.fs.dirname(file) })[1]
  if not ini or vim.fn.executable(pio) == 0 then
    return
  end
  local root = vim.fs.dirname(ini)
  local db = mtime(root .. "/compile_commands.json")
  -- regenerate when missing, or when platformio.ini or the lib/ folder changed since
  local newest = math.max(mtime(ini) or 0, mtime(root .. "/lib") or 0)
  if (db and db >= newest) or running[root] then
    return
  end

  running[root] = true
  vim.notify("PlatformIO: generating compile_commands.json…", vim.log.levels.INFO)
  vim.system({ pio, "run", "-t", "compiledb", "-d", root }, { text = true }, function(res)
    vim.schedule(function()
      running[root] = nil
      if res.code ~= 0 then
        vim.notify("PlatformIO compiledb failed:\n" .. (res.stderr or res.stdout or ""), vim.log.levels.ERROR)
        return
      end
      vim.notify("PlatformIO: compile_commands.json ready, restarting clangd", vim.log.levels.INFO)
      if #vim.lsp.get_clients({ name = "clangd" }) > 0 then
        vim.cmd("lsp restart clangd")
      end
    end)
  end)
end

-- registered here, not in a plugin `init`: lazy.nvim keeps only one `init` per plugin,
-- and cspell.lua already defines one for nvim-lspconfig
vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile" }, {
  group = vim.api.nvim_create_augroup("platformio_compiledb", { clear = true }),
  pattern = { "*.c", "*.cpp", "*.cc", "*.h", "*.hpp", "*.ino" },
  callback = function(args)
    ensure_compiledb(args.buf)
  end,
})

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
