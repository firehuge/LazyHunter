local _, ns = ...

local function PrintHelp()
    ns.Print("Commands:")
    ns.Print("/lh  or  /lazyhunter  — show or hide the Hunter dashboard")
    ns.Print("/lh show | hide  — open or close the dashboard")
    ns.Print("/lh auto  — follow your current level bracket again")
    ns.Print("/lh button  — show or hide the minimap button")
    ns.Print("/lh minimap  — show or hide the minimap button")
    ns.Print("/lh minimap reset  — restore the default minimap rim position")
    ns.Print("/lh reset  — reset dashboard position, size, and bracket view")
    ns.Print("/lh help  — show this help")
end

local function HandleSlash(msg)
    msg = string.lower(strtrim(msg or ""))
    if msg == "" then
        ns.ToggleDashboard()
    elseif msg == "show" or msg == "on" then
        ns.ShowDashboard()
    elseif msg == "hide" or msg == "off" then
        ns.HideDashboard()
    elseif msg == "auto" then
        ns.UseAutoBracket()
        ns.ShowDashboard()
        ns.Print("Bracket view is following your current level again.")
    elseif msg == "button" then
        ns.HandleMinimapCommand("")
    elseif msg == "minimap" or string.match(msg, "^minimap%s") then
        ns.HandleMinimapCommand(string.match(msg, "^minimap%s+(.+)$") or "")
    elseif msg == "reset" then
        ns.ResetUI()
    elseif msg == "help" then
        PrintHelp()
    else
        PrintHelp()
    end
end

function ns.RegisterSlash()
    SLASH_LAZYHUNTER1 = "/lh"
    SLASH_LAZYHUNTER2 = "/lazyhunter"
    SlashCmdList.LAZYHUNTER = HandleSlash
end
