function Get-ViewConfig {
    [PSCustomObject]@{
        MainMenu = "Status"; MainMenuPrio = 40
        SubMenu  = "Tickets"; SubMenuPrio = 10
        Enabled  = $true; StatusText = "Status - Tickets"
        SettingsFunc = ""; MainFunc = "Show-StatusTickets"
    }
}

function Global:Show-StatusTickets {
    $Global:panelChildForm.Controls.Clear()
    $Global:panelChildForm.AutoScroll = $true
    $lbl = New-Object System.Windows.Forms.Label
    $lbl.Text = "Tele2 - Import"
    $lbl.ForeColor = $Global:colorTextWhite
    $lbl.Location = New-Object System.Drawing.Point(20, 20)
    $lbl.AutoSize = $true
    $Global:panelChildForm.Controls.Add($lbl)
}
