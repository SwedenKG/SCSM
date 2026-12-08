function Get-ViewConfig {
    [PSCustomObject]@{
        MainMenu = "Orchestrator"; MainMenuPrio = 9000
        SubMenu  = "Runbooks"; SubMenuPrio = 10
        Enabled  = $true; StatusText = "Hantera Orchestrator Runbooks"
        SettingsFunc = ""; MainFunc = "Show-OrchestratorRunbooks"
    }
}

function Global:Show-OrchestratorRunbooks {
    $Global:panelChildForm.Controls.Clear()
    $Global:panelChildForm.AutoScroll = $true
    $lbl = New-Object System.Windows.Forms.Label
    $lbl.Text = "Orchestrator Runbooks"
    $lbl.ForeColor = $Global:colorTextWhite
    $lbl.Location = New-Object System.Drawing.Point(20, 20)
    $lbl.AutoSize = $true
    $Global:panelChildForm.Controls.Add($lbl)
}
