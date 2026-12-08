function Get-ViewConfig {
    [PSCustomObject]@{
        MainMenu = "Managementpack"; MainMenuPrio = 9000
        SubMenu  = "Skapa MP"; SubMenuPrio = 10
        Enabled  = $true; StatusText = "Skapa nytt Management Packs"
        SettingsFunc = ""; MainFunc = "Show-ManagementPacksSkapa"
    }
}

function Global:Show-ManagementPacksSkapa {
    $Global:panelChildForm.Controls.Clear()
    $Global:panelChildForm.AutoScroll = $true
    $lbl = New-Object System.Windows.Forms.Label
    $lbl.Text = "Skapa Management Packs"
    $lbl.ForeColor = $Global:colorTextWhite
    $lbl.Location = New-Object System.Drawing.Point(20, 20)
    $lbl.AutoSize = $true
    $Global:panelChildForm.Controls.Add($lbl)
}
