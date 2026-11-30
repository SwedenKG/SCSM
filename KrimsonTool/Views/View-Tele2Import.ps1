
function Get-ViewConfig {
    [PSCustomObject]@{
        MainMenu = "Tele2"; MainMenuPrio = 30
        SubMenu  = "Import"; SubMenuPrio = 10
        Enabled  = $true; StatusText = "Tele2 - Import"
        SettingsFunc = ""; MainFunc = "Show-Tele2Import"
    }
}

function Global:Show-Tele2Import {
    $Global:panelChildForm.Controls.Clear()
    $Global:panelChildForm.AutoScroll = $true
    $lbl = New-Object System.Windows.Forms.Label
    $lbl.Text = "Tele2 - Import"
    $lbl.ForeColor = $Global:colorTextWhite
    $lbl.Location = New-Object System.Drawing.Point(20, 20)
    $lbl.AutoSize = $true
    $Global:panelChildForm.Controls.Add($lbl)
}
