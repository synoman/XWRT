-- XTools hardware check LuCI entry (reserved; script at /usr/sbin/hw-check.sh)
module("luci.controller.hwcheck", package.seeall)
function index()
    entry({"admin", "system", "hwcheck"}, template("hwcheck/index"), _("硬件全面检测"), 90)
    entry({"admin", "system", "hwcheck", "run"}, call("run_hwcheck")).leaf = true
end
function run_hwcheck()
    local mode = luci.http.formvalue("mode") or "full"
    if not mode:match("^(full|eth|wifi|sys|led)$") then mode = "full" end
    luci.http.prepare_content("text/plain; charset=utf-8")
    local p = io.popen("/usr/sbin/hw-check.sh " .. mode .. " 2>&1")
    if p then luci.http.write(p:read("*a") or ""); p:close()
    else luci.http.write("hw-check.sh 未安装") end
end
