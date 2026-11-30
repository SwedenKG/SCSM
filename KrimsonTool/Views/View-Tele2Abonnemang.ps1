function Get-ViewConfig {
    [PSCustomObject]@{
        MainMenu = "Tele2"; MainMenuPrio = 30
        SubMenu  = "Abonnemang"; SubMenuPrio = 10
        Enabled  = $true; StatusText = "Hantera Tele2-abonnemang"
        SettingsFunc = ""; MainFunc = "Show-Tele2Abonnemang"
    }
}

function Global:Show-Tele2Abonnemang {
    $Global:panelChildForm.Controls.Clear()
    $Global:panelChildForm.AutoScroll = $true
    $lbl = New-Object System.Windows.Forms.Label
    $lbl.Text = "Tele2 - Abonnemang (Redo att byggas ut)"
    $lbl.ForeColor = $Global:colorTextWhite
    $lbl.Location = New-Object System.Drawing.Point(20, 20)
    $lbl.AutoSize = $true
    $Global:panelChildForm.Controls.Add($lbl)
}
