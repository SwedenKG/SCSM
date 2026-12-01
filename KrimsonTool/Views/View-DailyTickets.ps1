function Get-ViewConfig {
    return [PSCustomObject]@{
        MainMenu     = "Daily"
        MainMenuPrio = 10
        SubMenu      = "Tickets"
        SubMenuPrio  = 10
        Enabled      = $true
        StatusText  = "Displays Daily Active Tickets"
        MainFunc    = "Show-DailyTickets"
    }
}

function Global:Show-DailyTickets {

    if ($Global:panelChildForm) {
        $Global:panelChildForm.Controls.Clear()
    }

    $regPath = "HKCU:\Software\KrimsonTools\Settings\DailyTickets"
    $cfg = Get-ItemProperty -Path $regPath -ErrorAction SilentlyContinue
    $defaultGroup = if ($cfg.DefaultSupportGroup) { $cfg.DefaultSupportGroup } else { "IT Förvaltning Krimson" }
    $currentMode  = if ($cfg.DataSourceMode -in @("SQL", "SMLets")) { $cfg.DataSourceMode } else { "SQL" }
    $warnYellow   = if ($cfg.WarnDaysYellow) { [int]$cfg.WarnDaysYellow } else { 3 }
    $warnRed      = if ($cfg.WarnDaysRed)    { [int]$cfg.WarnDaysRed }    else { 7 }

    $panelWidth   = $Global:panelChildForm.ClientSize.Width - 40
    $panelHeight  = $Global:panelChildForm.ClientSize.Height - 85
    $anchorTopLR  = ([System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Left -bor [System.Windows.Forms.AnchorStyles]::Right)
    $anchorTopR   = ([System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Right)
    $anchorAll    = ([System.Windows.Forms.AnchorStyles]::Top -bor [System.Windows.Forms.AnchorStyles]::Bottom -bor [System.Windows.Forms.AnchorStyles]::Left -bor [System.Windows.Forms.AnchorStyles]::Right)

    # --- FILTERRAD ---
    $lblGroup = New-Object System.Windows.Forms.Label
    $lblGroup.Text = "Supportgrupp:"
    $lblGroup.ForeColor = $Global:colorTextWhite
    $lblGroup.Location = New-Object System.Drawing.Point(20, 15)
    $lblGroup.AutoSize = $true
    $Global:panelChildForm.Controls.Add($lblGroup)

    $cmbSupportGroup = New-Object System.Windows.Forms.ComboBox
    $cmbSupportGroup.Location = New-Object System.Drawing.Point(20, 35)
    $cmbSupportGroup.Size = New-Object System.Drawing.Size(340, 24)
    $cmbSupportGroup.DropDownStyle = "DropDownList"
    $Global:panelChildForm.Controls.Add($cmbSupportGroup)
    [void]$cmbSupportGroup.Items.Add("Alla supportgrupper")
    if ($defaultGroup) { [void]$cmbSupportGroup.Items.Add($defaultGroup); $cmbSupportGroup.SelectedItem = $defaultGroup } else { $cmbSupportGroup.SelectedIndex = 0 }

    $lblAnalyst = New-Object System.Windows.Forms.Label
    $lblAnalyst.Text = "Handläggare:"
    $lblAnalyst.ForeColor = $Global:colorTextWhite
    $lblAnalyst.Location = New-Object System.Drawing.Point(375, 15)
    $lblAnalyst.AutoSize = $true
    $Global:panelChildForm.Controls.Add($lblAnalyst)

    $cmbAnalyst = New-Object System.Windows.Forms.ComboBox
    $cmbAnalyst.Location = New-Object System.Drawing.Point(375, 35)
    $cmbAnalyst.Size = New-Object System.Drawing.Size(240, 24)
    $cmbAnalyst.DropDownStyle = "DropDownList"
    [void]$cmbAnalyst.Items.Add("Alla handläggare")
    $cmbAnalyst.SelectedIndex = 0
    $Global:panelChildForm.Controls.Add($cmbAnalyst)

    # Knappar förankrade till höger
    $btnFetch = New-Object System.Windows.Forms.Button
    $btnFetch.Text = "Hämta ärenden"
    $btnFetch.Location = New-Object System.Drawing.Point(($panelWidth - 255), 33)
    $btnFetch.Size = New-Object System.Drawing.Size(145, 28)
    $btnFetch.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $btnFetch.BackColor = $Global:colorBgSideMenu
    $btnFetch.ForeColor = $Global:colorTextWhite
    $btnFetch.Anchor = $anchorTopR
    $Global:panelChildForm.Controls.Add($btnFetch)

    $btnModeSwitch = New-Object System.Windows.Forms.Button
    $btnModeSwitch.Text = "Källa: $currentMode"
    $btnModeSwitch.Tag  = $currentMode
    $btnModeSwitch.Location = New-Object System.Drawing.Point(($panelWidth - 100), 33)
    $btnModeSwitch.Size = New-Object System.Drawing.Size(120, 28)
    $btnModeSwitch.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $btnModeSwitch.BackColor = $Global:colorBgMain
    $btnModeSwitch.ForeColor = $Global:colorAccent
    $btnModeSwitch.Anchor = $anchorTopR
    $Global:panelChildForm.Controls.Add($btnModeSwitch)

    # --- TABELL (DATAGRIDVIEW + DATATABLE) ---
    $dtTickets = New-Object System.Data.DataTable
    [void]$dtTickets.Columns.Add("ID", [string])
    [void]$dtTickets.Columns.Add("Rubrik", [string])
    [void]$dtTickets.Columns.Add("Status", [string])
    [void]$dtTickets.Columns.Add("Prio", [string])
    [void]$dtTickets.Columns.Add("Handläggare", [string])
    [void]$dtTickets.Columns.Add("Supportgrupp", [string])
    [void]$dtTickets.Columns.Add("Skapad", [datetime])
    [void]$dtTickets.Columns.Add("Sist Ändrad", [datetime])

    $dgvTickets = New-Object System.Windows.Forms.DataGridView
    $dgvTickets.Location = New-Object System.Drawing.Point(20, 72)
    $dgvTickets.Size = New-Object System.Drawing.Size($panelWidth, $panelHeight)
    $dgvTickets.Anchor = $anchorAll
    $dgvTickets.SelectionMode = "FullRowSelect"
    $dgvTickets.AllowUserToAddRows = $false
    $dgvTickets.RowHeadersVisible = $false
    $dgvTickets.ReadOnly = $true
    $dgvTickets.AutoGenerateColumns = $false
    $dgvTickets.BackgroundColor = $Global:colorBgMain
    $dgvTickets.BorderStyle = [System.Windows.Forms.BorderStyle]::FixedSingle
    $dgvTickets.EnableHeadersVisualStyles = $false
    $dgvTickets.ColumnHeadersDefaultCellStyle.BackColor = $Global:colorBgSideMenu
    $dgvTickets.ColumnHeadersDefaultCellStyle.ForeColor = $Global:colorTextWhite
    $dgvTickets.DataSource = $dtTickets
    $Global:panelChildForm.Controls.Add($dgvTickets)

    foreach ($colDef in @(
        @{ Prop="ID";           Header="ID";           Mode="AllCells"; Fmt="" },
        @{ Prop="Rubrik";       Header="Rubrik";       Mode="Fill";     Fmt="" },
        @{ Prop="Status";       Header="Status";       Mode="AllCells"; Fmt="" },
        @{ Prop="Prio";         Header="Prio";         Mode="AllCells"; Fmt="" },
        @{ Prop="Handläggare";  Header="Handläggare";  Mode="AllCells"; Fmt="" },
        @{ Prop="Supportgrupp"; Header="Supportgrupp"; Mode="AllCells"; Fmt="" },
        @{ Prop="Skapad";       Header="Skapad";       Mode="AllCells"; Fmt="yyyy-MM-dd HH:mm" },
        @{ Prop="Sist Ändrad";  Header="Sist Ändrad";  Mode="AllCells"; Fmt="yyyy-MM-dd HH:mm" }
    )) {
        $col = New-Object System.Windows.Forms.DataGridViewTextBoxColumn
        $col.DataPropertyName = $colDef.Prop
        $col.HeaderText = $colDef.Header
        $col.AutoSizeMode = $colDef.Mode
        if ($colDef.Fmt) { $col.DefaultCellStyle.Format = $colDef.Fmt }
        [void]$dgvTickets.Columns.Add($col)
    }

    # --- FÄRGKODNING BASERAD PÅ ÄRENDETS ÅLDER ---
    $dgvTickets.Add_CellFormatting({
        param($sender, $e)
        if ($e.RowIndex -lt 0 -or -not $dgvTickets.Rows[$e.RowIndex].DataBoundItem) { return }
        $dr = $dgvTickets.Rows[$e.RowIndex].DataBoundItem.Row
        if ($dr["Skapad"] -is [datetime]) {
            $ageDays = ((Get-Date) - [datetime]$dr["Skapad"]).TotalDays
            if ($ageDays -ge $warnRed) {
                $e.CellStyle.BackColor = [System.Drawing.Color]::Crimson
                $e.CellStyle.ForeColor = [System.Drawing.Color]::White
            } elseif ($ageDays -ge $warnYellow) {
                $e.CellStyle.BackColor = [System.Drawing.Color]::Gold
                $e.CellStyle.ForeColor = [System.Drawing.Color]::Black
            } else {
                $e.CellStyle.BackColor = [System.Drawing.Color]::LightGreen
                $e.CellStyle.ForeColor = [System.Drawing.Color]::Black
            }
        }
    }.GetNewClosure())

        $btnModeSwitch.Add_Click({
        $btnModeSwitch.Tag  = if ($btnModeSwitch.Tag -eq "SQL") { "SMLets" } else { "SQL" }
        $btnModeSwitch.Text = "Källa: $($btnModeSwitch.Tag)"
        Write-KrimsonLog "Daily Tickets: Växlade datakälla till $($btnModeSwitch.Tag)" -UpdateStatus
    }.GetNewClosure())

    $btnFetch.Add_Click({
        $mode = $btnModeSwitch.Tag
        $selGrp = [string]$cmbSupportGroup.SelectedItem
        $selAna = [string]$cmbAnalyst.SelectedItem
        $btnFetch.Enabled = $false
        $dtTickets.Clear()
        Write-KrimsonLog "Daily Tickets: Hämtar supportgrupper & incidenter via $mode (Grupp: $selGrp, Handläggare: $selAna)..." -UpdateStatus
        [System.Windows.Forms.Application]::DoEvents()

        try {
            if ($mode -eq "SQL") {
                if ($cmbSupportGroup.Items.Count -le 2) {
                    $sqlGrp = "SELECT DISTINCT ds.DisplayName FROM EnumType et WITH (NOLOCK) INNER JOIN DisplayStringView ds WITH (NOLOCK) ON et.EnumTypeId = ds.LTStringId WHERE et.ParentEnumTypeId = (SELECT EnumTypeId FROM EnumType WITH (NOLOCK) WHERE EnumTypeName = 'IncidentTierQueuesEnum') AND ds.LanguageCode = 'ENU' AND ds.DisplayName IS NOT NULL ORDER BY ds.DisplayName"
                    $dtGrp = Invoke-KrimsonSql -Query $sqlGrp
                    $cmbSupportGroup.Items.Clear(); [void]$cmbSupportGroup.Items.Add("Alla supportgrupper")
                    foreach ($r in $dtGrp.Rows) { [void]$cmbSupportGroup.Items.Add($r["DisplayName"]) }
                    if ($selGrp -and $cmbSupportGroup.Items.Contains($selGrp)) { $cmbSupportGroup.SelectedItem = $selGrp } else { $cmbSupportGroup.SelectedIndex = 0 }
                    $selGrp = [string]$cmbSupportGroup.SelectedItem
                }

                $dtCols = Invoke-KrimsonSql -Query "SELECT COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'MT_System`$WorkItem`$Incident'"
                $cols = @($dtCols.Rows | ForEach-Object { $_["COLUMN_NAME"] })
                $cId   = ($cols | Where-Object { $_ -like "Id_*" } | Select-Object -First 1)
                $cTit  = ($cols | Where-Object { $_ -like "Title_*" } | Select-Object -First 1)
                $cStat = ($cols | Where-Object { $_ -like "Status_*" } | Select-Object -First 1)
                $cPrio = ($cols | Where-Object { $_ -like "Priority_*" } | Select-Object -First 1)
                $cTier = ($cols | Where-Object { $_ -like "TierQueue_*" } | Select-Object -First 1)

                $grpWhere = if ($selGrp -and $selGrp -ne "Alla supportgrupper") { "AND dsTier.DisplayName = N'$($selGrp.Replace("'","''"))'" } else { "" }
                $sqlInc = "SELECT i.[$cId] AS ID, i.[$cTit] AS Rubrik, ISNULL(dsStat.DisplayName, '') AS Status, ISNULL(CAST(i.[$cPrio] AS NVARCHAR(10)), '') AS Prio, ISNULL(dsTier.DisplayName, '') AS Supportgrupp, ISNULL(u.DisplayName, '') AS Handlaggare, b.TimeAdded AS Skapad, b.LastModified AS SistAndrad FROM [MT_System`$WorkItem`$Incident] i WITH (NOLOCK) INNER JOIN BaseManagedEntity b WITH (NOLOCK) ON i.BaseManagedEntityId = b.BaseManagedEntityId LEFT JOIN DisplayStringView dsStat WITH (NOLOCK) ON i.[$cStat] = dsStat.LTStringId AND dsStat.LanguageCode = 'ENU' LEFT JOIN DisplayStringView dsTier WITH (NOLOCK) ON i.[$cTier] = dsTier.LTStringId AND dsTier.LanguageCode = 'ENU' LEFT JOIN Relationship r WITH (NOLOCK) ON r.SourceEntityId = b.BaseManagedEntityId AND r.IsDeleted = 0 AND r.RelationshipTypeId = (SELECT RelationshipTypeId FROM RelationshipType WITH (NOLOCK) WHERE RelationshipTypeName = 'System.WorkItemAssignedToUser') LEFT JOIN BaseManagedEntity u WITH (NOLOCK) ON r.TargetEntityId = u.BaseManagedEntityId WHERE b.IsDeleted = 0 AND ISNULL(dsStat.DisplayName, '') NOT IN ('Closed', 'Resolved') $grpWhere ORDER BY b.TimeAdded DESC"
                $dtRes = Invoke-KrimsonSql -Query $sqlInc
                $analysts = New-Object System.Collections.Generic.HashSet[string]
                foreach ($row in $dtRes.Rows) {
                    $ana = [string]$row["Handlaggare"]
                    if ($ana) { [void]$analysts.Add($ana) }
                    if ($selAna -eq "Alla handläggare" -or $ana -eq $selAna) {
                        [void]$dtTickets.Rows.Add($row["ID"], $row["Rubrik"], $row["Status"], $row["Prio"], $ana, $row["Supportgrupp"], [datetime]$row["Skapad"], [datetime]$row["SistAndrad"])
                    }
                }
                $cmbAnalyst.Items.Clear(); [void]$cmbAnalyst.Items.Add("Alla handläggare")
                foreach ($a in ($analysts | Sort-Object)) { [void]$cmbAnalyst.Items.Add($a) }
                if ($selAna -and $cmbAnalyst.Items.Contains($selAna)) { $cmbAnalyst.SelectedItem = $selAna } else { $cmbAnalyst.SelectedIndex = 0 }
            } else {
                $regBase = "HKCU:\Software\KrimsonTools\Settings"
                $actProf = (Get-ItemProperty "HKCU:\Software\KrimsonTools" -ErrorAction SilentlyContinue).LastActiveEnvironment
                if (-not $actProf) { $actProf = (Get-ItemProperty "$regBase\Global" -ErrorAction SilentlyContinue).AktivProfil }
                if (-not $actProf) { throw "Ingen aktiv miljöprofil är vald." }
                $rawSrv  = (Get-ItemProperty "$regBase\MiljoProfiler\$actProf" -ErrorAction SilentlyContinue).SCSM_Server
                $scsmSrv = ($rawSrv -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ } | Select-Object -First 1)
                if (-not $scsmSrv) { throw "SCSM_Server saknas för profilen '$actProf'." }

                $modInfo = Get-Module -Name SMLets
                Write-KrimsonLog "Daily Tickets: Kör SMLets (Modul: $($modInfo.Path)) mot [$scsmSrv] (Profil: $actProf)..."
                if ($cmbSupportGroup.Items.Count -le 2) {
                    Write-KrimsonLog "SMLets-fråga: Get-SCSMEnumeration -Name 'IncidentTierQueuesEnum' -ComputerName $scsmSrv"
                    $rootEnum = Get-SCSMEnumeration -Name "IncidentTierQueuesEnum" -ComputerName $scsmSrv
                    $enums = Get-SCSMEnumeration -ComputerName $scsmSrv | Where-Object { $_.Parent -and $_.Parent.Id -eq $rootEnum.Id } | Sort-Object DisplayName
                    $cmbSupportGroup.Items.Clear(); [void]$cmbSupportGroup.Items.Add("Alla supportgrupper")
                    foreach ($e in $enums) { if ($e.DisplayName) { [void]$cmbSupportGroup.Items.Add($e.DisplayName) } }
                    if ($selGrp -and $cmbSupportGroup.Items.Contains($selGrp)) { $cmbSupportGroup.SelectedItem = $selGrp } else { $cmbSupportGroup.SelectedIndex = 0 }
                    $selGrp = [string]$cmbSupportGroup.SelectedItem
                }

                Write-KrimsonLog "SMLets-fråga: Get-SCSMObject -Class 'System.WorkItem.Incident' -ComputerName $scsmSrv"
                $incClass = Get-SCSMClass -Name "System.WorkItem.Incident$" -ComputerName $scsmSrv
                $relAss   = Get-SCSMRelationshipClass -Name "System.WorkItemAssignedToUser$" -ComputerName $scsmSrv
                $incs     = Get-SCSMObject -Class $incClass -ComputerName $scsmSrv | Where-Object { $_.Status.DisplayName -notin @("Closed", "Resolved") }
                Write-KrimsonLog "SMLets svar: $($incs.Count) öppna incidenter hämtade från [$scsmSrv]."

                $analysts = New-Object System.Collections.Generic.HashSet[string]
                foreach ($inc in $incs) {
                    $tier = if ($inc.TierQueue.DisplayName) { $inc.TierQueue.DisplayName } elseif ($inc.TierQueue.Id) { (Get-SCSMEnumeration -Id $inc.TierQueue.Id -ComputerName $scsmSrv -ErrorAction SilentlyContinue).DisplayName } else { "" }
                    if ($selGrp -ne "Alla supportgrupper" -and $tier -ne $selGrp) { continue }
                    $anaObj = Get-SCSMRelationshipObject -BySource $inc -ComputerName $scsmSrv | Where-Object { $_.RelationshipId -eq $relAss.Id -and -not $_.IsDeleted } | Select-Object -First 1
                    $ana = if ($anaObj) { $anaObj.TargetObject.DisplayName } else { "" }
                    if ($ana) { [void]$analysts.Add($ana) }
                    if ($selAna -ne "Alla handläggare" -and $ana -ne $selAna) { continue }
                    [void]$dtTickets.Rows.Add($inc.Id, $inc.Title, $inc.Status.DisplayName, $inc.Priority, $ana, $tier, $inc.TimeAdded, $inc.LastModified)
                }
                $cmbAnalyst.Items.Clear(); [void]$cmbAnalyst.Items.Add("Alla handläggare")
                foreach ($a in ($analysts | Sort-Object)) { [void]$cmbAnalyst.Items.Add($a) }
                if ($selAna -and $cmbAnalyst.Items.Contains($selAna)) { $cmbAnalyst.SelectedItem = $selAna } else { $cmbAnalyst.SelectedIndex = 0 }
            }
            Write-KrimsonLog "Daily Tickets: Hämtade $($dtTickets.Rows.Count) aktiva incidenter via $mode." -UpdateStatus
        } catch {
            Write-KrimsonLog "Daily Tickets FEL ($mode): $($_.Exception.Message)" -UpdateStatus
        } finally {
            $btnFetch.Enabled = $true
            $btnFetch.ForeColor = $Global:colorTextWhite
            $btnFetch.Refresh()
        }
    }.GetNewClosure())

    # --- LADDA SUPPORTGRUPPER AUTOMATISKT VID START ---
    $loadGroups = {
        try {
            $m = [string]$btnModeSwitch.Tag
            if ($m -eq "SQL") {
                $dtG = Invoke-KrimsonSql -Query "SELECT DISTINCT ds.DisplayName FROM EnumType et WITH (NOLOCK) INNER JOIN DisplayStringView ds WITH (NOLOCK) ON et.EnumTypeId = ds.LTStringId WHERE et.ParentEnumTypeId = (SELECT EnumTypeId FROM EnumType WITH (NOLOCK) WHERE EnumTypeName = 'IncidentTierQueuesEnum') AND ds.LanguageCode = 'ENU' AND ds.DisplayName IS NOT NULL ORDER BY ds.DisplayName"
                $cmbSupportGroup.Items.Clear(); [void]$cmbSupportGroup.Items.Add("Alla supportgrupper")
                foreach ($r in $dtG.Rows) { [void]$cmbSupportGroup.Items.Add($r["DisplayName"]) }
            } else {
                $rb = "HKCU:\Software\KrimsonTools\Settings"
                $ap = (Get-ItemProperty "HKCU:\Software\KrimsonTools" -ErrorAction SilentlyContinue).LastActiveEnvironment
                if (-not $ap) { $ap = (Get-ItemProperty "$rb\Global" -ErrorAction SilentlyContinue).AktivProfil }
                $srv = ((Get-ItemProperty "$rb\MiljoProfiler\$ap" -ErrorAction SilentlyContinue).SCSM_Server -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ } | Select-Object -First 1)
                if ($srv) {
                    $rootE = Get-SCSMEnumeration -Name "IncidentTierQueuesEnum" -ComputerName $srv
                    $enums = Get-SCSMEnumeration -ComputerName $srv | Where-Object { $_.Parent -and $_.Parent.Id -eq $rootE.Id } | Sort-Object DisplayName
                    $cmbSupportGroup.Items.Clear(); [void]$cmbSupportGroup.Items.Add("Alla supportgrupper")
                    foreach ($e in $enums) { if ($e.DisplayName) { [void]$cmbSupportGroup.Items.Add($e.DisplayName) } }
                }
            }
            if ($defaultGroup -and $cmbSupportGroup.Items.Contains($defaultGroup)) { $cmbSupportGroup.SelectedItem = $defaultGroup } else { $cmbSupportGroup.SelectedIndex = 0 }
        } catch {
            Write-KrimsonLog "Daily Tickets: Kunde inte förladda supportgrupper: $($_.Exception.Message)"
        }
    }.GetNewClosure()

    & $loadGroups
}
