function Get-ViewConfig {
    [PSCustomObject]@{
        MainMenu = "Statistik"; MainMenuPrio = 40
        SubMenu  = "Tickets"; SubMenuPrio = 10
        Enabled  = $true; StatusText = "Statistik - Tickets"
        SettingsFunc = ""; MainFunc = "Show-StatistikTickets"
    }
}

function Global:Show-StatistikTickets {
    $Global:panelChildForm.Controls.Clear()
    $Global:panelChildForm.AutoScroll = $true
    $lbl = New-Object System.Windows.Forms.Label
    $lbl.Text = "Statistik - Tickets"
    $lbl.ForeColor = $Global:colorTextWhite
    $lbl.Location = New-Object System.Drawing.Point(20, 20)
    $lbl.AutoSize = $true
    $Global:panelChildForm.Controls.Add($lbl)
}
