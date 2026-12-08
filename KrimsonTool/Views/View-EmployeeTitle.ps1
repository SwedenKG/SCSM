function Get-ViewConfig {
    [PSCustomObject]@{
        MainMenu = "Employee"; MainMenuPrio = 9000
        SubMenu  = "Title"; SubMenuPrio = 10
        Enabled  = $true; StatusText = "Anställningstitlar"
        SettingsFunc = ""; MainFunc = "Show-EmployeeTitle"
    }
}

function Global:Show-EmployeeTitle {
    $Global:panelChildForm.Controls.Clear()
    $Global:panelChildForm.AutoScroll = $true
    $lbl = New-Object System.Windows.Forms.Label
    $lbl.Text = "Anställningstitlar"
    $lbl.ForeColor = $Global:colorTextWhite
    $lbl.Location = New-Object System.Drawing.Point(20, 20)
    $lbl.AutoSize = $true
    $Global:panelChildForm.Controls.Add($lbl)
}
