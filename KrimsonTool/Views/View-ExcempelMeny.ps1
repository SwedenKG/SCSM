function Get-ViewConfig {
    [PSCustomObject]@{
        MainMenu = "Exempel"; MainMenuPrio = 9000
        SubMenu  = "Meny"; SubMenuPrio = 10
        Enabled  = $false; StatusText = "Meny Exempel"
        SettingsFunc = ""; MainFunc = "Show-ExcempelMeny"
    }
}

function Global:Show-ExcempelMeny {
    $Global:panelChildForm.Controls.Clear()
    $Global:panelChildForm.AutoScroll = $true
    $lbl = New-Object System.Windows.Forms.Label
    $lbl.Text = "Exempel - Meny"
    $lbl.ForeColor = $Global:colorTextWhite
    $lbl.Location = New-Object System.Drawing.Point(20, 20)
    $lbl.AutoSize = $true
    $Global:panelChildForm.Controls.Add($lbl)
}
