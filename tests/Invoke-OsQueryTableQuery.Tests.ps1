BeforeAll {
    Import-Module "$PSScriptRoot/../osquery.psd1" -Force -WarningAction SilentlyContinue
}

AfterAll {
    Remove-Module osquery -Force
}

Describe 'Invoke-OsQueryTableQuery' {
    It 'reports native errors even if stdout contains an empty array' {
        Mock Invoke-Command -ModuleName osquery {
            [pscustomobject]@{ ExitCode = 1; Json = '[]'; Diagnostics = 'no such table: fixture' }
        }
        { Invoke-OsQueryTableQuery -Table fixture -ErrorAction Stop } | Should -Throw '*exit code 1*no such table*'
        $rows = @(Invoke-OsQueryTableQuery -Table fixture -ErrorAction SilentlyContinue -ErrorVariable failures)
        $rows.Count | Should -Be 0
        $failures.Count | Should -BeGreaterThan 0
    }

    It 'returns no rows for a successful empty result' {
        Mock Invoke-Command -ModuleName osquery { @{ ExitCode = 0; Json = '[]' } }
        @(Invoke-OsQueryTableQuery -Query 'select 1 where 0' -ErrorAction Stop).Count | Should -Be 0
    }

    It 'keeps diagnostics out of remote result rows' {
        Mock Invoke-Command -ModuleName osquery {
            @{ ExitCode = 0; Json = '[{"id":1},{"id":2}]'; Diagnostics = 'partial data' }
        }
        $rows = @(Invoke-OsQueryTableQuery -ComputerName fixture -Table sample -TimeoutSec 7 -WarningVariable notices -WarningAction SilentlyContinue)
        $rows.Count | Should -Be 2
        $rows[1].id | Should -Be 2
        "$notices" | Should -Match 'partial data'
        Should -Invoke Invoke-Command -ModuleName osquery -ParameterFilter {
            $ComputerName -eq 'fixture' -and $ArgumentList.Count -eq 2 -and $ArgumentList[1] -eq 7 -and $ArgumentList[0] -eq 'SELECT * FROM sample;'
        }
    }

    It 'rejects invalid output <payload>' -ForEach @(@{payload=''}, @{payload='{}'}, @{payload='[broken'}) {
        Mock Invoke-Command -ModuleName osquery { @{ ExitCode = 0; Json = $payload } }
        { Invoke-OsQueryTableQuery -Table fixture -ErrorAction Stop } | Should -Throw
    }

    It 'reports schema query failures through the same interface' {
        Mock Invoke-Command -ModuleName osquery { @{ ExitCode = 1; Json = '[]'; Diagnostics = 'registry unavailable' } }
        { Get-OsQuerySchema -ErrorAction Stop } | Should -Throw '*registry unavailable*'
    }

    It 'reports a missing local executable' {
        $savedPath = $env:PATH
        try {
            $env:PATH = $TestDrive
            { Invoke-OsQueryTableQuery -Table fixture -ErrorAction Stop } | Should -Throw '*osqueryi not found*'
        } finally {
            $env:PATH = $savedPath
        }
    }

    It 'propagates connection failures' {
        Mock Invoke-Command -ModuleName osquery { throw 'connection failed' }
        { Invoke-OsQueryTableQuery -ComputerName fixture -Table sample -ErrorAction Stop } | Should -Throw '*connection failed*'
    }

    It 'distinguishes a real SQL failure from an empty result' -Skip:(!(Get-Command osqueryi -CommandType Application -ErrorAction SilentlyContinue)) {
        { Invoke-OsQueryTableQuery -Table osquery_nonexistent_test_table -ErrorAction Stop } | Should -Throw '*exit code*'
        @(Invoke-OsQueryTableQuery -Query 'SELECT 1 WHERE 0' -ErrorAction Stop).Count | Should -Be 0
        (Invoke-OsQueryTableQuery -Query 'SELECT 1 AS ok' -ErrorAction Stop).ok | Should -Be 1
    }

    It 'rejects invalid bounds and multiple bounded statements' {
        { Invoke-OsQueryTableQuery -Table fixture -Limit -1 } | Should -Throw
        { Invoke-OsQueryTableQuery -Table fixture -TimeoutSec 0 } | Should -Throw
        { Invoke-OsQueryTableQuery -Query 'SELECT 1; SELECT 2' -Limit 1 -ErrorAction Stop } | Should -Throw '*single SELECT*'
    }

    It 'forwards limits and timeouts from inventory wrappers' {
        Mock Invoke-OsQueryTableQuery -ModuleName osquery {}
        Get-OsQueryDisk -Limit 3 -TimeoutSec 9
        Should -Invoke Invoke-OsQueryTableQuery -ModuleName osquery -ParameterFilter { $Limit -eq 3 -and $TimeoutSec -eq 9 }
    }

    It 'honors ordering, quoted semicolons and existing limits' -Skip:(!(Get-Command osqueryi -CommandType Application -ErrorAction SilentlyContinue)) {
        $sql = "SELECT 'a;b' AS label UNION ALL SELECT 'c' ORDER BY label DESC"
        $rows = @(Invoke-OsQueryTableQuery -Query $sql -Limit 1 -ErrorAction Stop)
        $rows.Count | Should -Be 1
        $rows[0].label | Should -Be 'c'
        @(Invoke-OsQueryTableQuery -Query "$sql LIMIT 1;" -Limit 5 -ErrorAction Stop).Count | Should -Be 1
    }

    It 'terminates a sleeping executable and discards partial output' -Skip:$IsWindows {
        $oldPath = $env:PATH
        $stub = Join-Path $TestDrive osqueryi
        $pidFile = Join-Path $TestDrive 'child.pid'
        @"
#!/bin/sh
echo `$`$ > "$pidFile"
echo '[{"partial":1}]'
exec /bin/sleep 20
"@ | Set-Content $stub
        chmod +x $stub
        try {
            $env:PATH = $TestDrive
            $timer = [Diagnostics.Stopwatch]::StartNew()
            { Invoke-OsQueryTableQuery -Table fixture -TimeoutSec 1 -ErrorAction Stop } | Should -Throw '*timed out*'
            $timer.Elapsed.TotalSeconds | Should -BeLessThan 10
            Get-Process -Id ([int](Get-Content $pidFile)) -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
        } finally {
            $env:PATH = $oldPath
        }
    }
}
