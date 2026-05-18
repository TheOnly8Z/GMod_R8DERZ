include( "shared.lua" )

hook.Add( "InitPostEntity", "R8_Init", function()
    net.Start("r8_player_loaded")
    net.SendToServer()
end )