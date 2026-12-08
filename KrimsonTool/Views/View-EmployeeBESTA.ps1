function Get-ViewConfig {
    [PSCustomObject]@{
        MainMenu = "Employee"; MainMenuPrio = 900
        SubMenu  = "BESTA"; SubMenuPrio = 10
        Enabled  = $true; StatusText = "BESTA-Koder"
        SettingsFunc = ""; MainFunc = "Show-EmployeeBESTA"
    }
}

function Global:Show-EmployeeBESTA {
    $Global:panelChildForm.Controls.Clear()
    $Global:panelChildForm.AutoScroll = $true
    $lbl = New-Object System.Windows.Forms.Label
    $lbl.Text = "BESTA-Koder"
    $lbl.ForeColor = $Global:colorTextWhite
    $lbl.Location = New-Object System.Drawing.Point(20, 20)
    $lbl.AutoSize = $true
    $Global:panelChildForm.Controls.Add($lbl)
}
