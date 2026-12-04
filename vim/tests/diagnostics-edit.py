import os
from pathlib import Path
import sys

import pynvim


root = Path(__file__).resolve().parents[1] / "vim.symlink"
nvim = pynvim.attach(
    "child", argv=[os.environ.get("NVIM", "nvim"), "--embed", "--headless", "-u", "NONE", "-i", "NONE"]
)
try:
    nvim.command("set nocompatible")
    nvim.options["runtimepath"] = (
        str(root) + "," + os.environ["ULTISNIPS_RTP"] + "," + nvim.options["runtimepath"]
    )
    nvim.vars["python3_host_prog"] = sys.executable
    nvim.vars["UltiSnipsSnippetDirectories"] = ["snips"]
    nvim.vars["UltiSnipsExpandTrigger"] = "<tab>"
    nvim.command("runtime plugin/UltiSnips.vim")

    def expand(filetype, lines, line, linter, diagnostic_line, code):
        nvim.command("py3 UltiSnips_Manager._leaving_buffer()")
        nvim.command("enew!")
        nvim.current.buffer[:] = lines
        nvim.current.buffer.options["filetype"] = filetype
        buffer = nvim.current.buffer.number
        nvim.vars["ale_buffer_info"] = {
            str(buffer): {
                "loclist": [{"bufnr": buffer, "linter_name": linter, "lnum": diagnostic_line, "code": code}]
            }
        }
        nvim.current.window.cursor = (line, 0)
        nvim.input("A")
        nvim.input("<Tab>")

    expand("javascript", ["// eslint", "const x = foo;"], 1, "eslint", 2, "no-foo")
    assert nvim.current.buffer[0] == "// eslint-disable-next-line no-foo", nvim.current.buffer[:]
    nvim.input("custom-rule")
    nvim.input("<Esc>")
    assert nvim.current.buffer[0] == "// eslint-disable-next-line custom-rule", nvim.current.buffer[:]

    expand("javascript", ["const x = foo; // eslint"], 1, "eslint", 1, "no-foo")
    assert nvim.current.buffer[0] == "const x = foo; // eslint-disable-line no-foo", nvim.current.buffer[:]
    nvim.input("custom-rule")
    nvim.input("<Esc>")
    assert nvim.current.buffer[0] == "const x = foo; // eslint-disable-line custom-rule", nvim.current.buffer[:]

    expand("sh", ["# shellcheck", "echo $x"], 1, "shellcheck", 2, "SC2086")
    assert nvim.current.buffer[0] == "# shellcheck disable=SC2086", nvim.current.buffer[:]
    nvim.input("SC2154")
    nvim.input("<Esc>")
    assert nvim.current.buffer[0] == "# shellcheck disable=SC2154", nvim.current.buffer[:]
finally:
    try:
        nvim.command("qa!")
    except EOFError:
        pass
