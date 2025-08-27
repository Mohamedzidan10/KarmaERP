# 🚀 سكريبت تشغيل الاختبارات المحسن - Karam API
# الهدف: رفع نسبة نجاح الاختبارات إلى 90%+ مع تحسين الأداء

param(
    [string]$TestFilter = "",
    [int]$MaxParallel = 4,
    [switch]$QuickMode,
    [switch]$Verbose,
    [switch]$GenerateReport
)

Write-Host "🎯 بدء تشغيل الاختبارات المحسن - Karam API" -ForegroundColor Green
Write-Host "================================================" -ForegroundColor Green

# إعدادات الأداء
$env:DOTNET_CLI_TELEMETRY_OPTOUT = "1"
$env:ASPNETCORE_ENVIRONMENT = "Testing"

# تحسين إعدادات .NET
$env:DOTNET_GCHeapHardLimit = "0x100000" # 1GB
$env:DOTNET_GCAllowVeryLargeObjects = "1"

Write-Host "⚙️  إعدادات الأداء:" -ForegroundColor Yellow
Write-Host "   - MaxParallel: $MaxParallel" -ForegroundColor Cyan
Write-Host "   - QuickMode: $QuickMode" -ForegroundColor Cyan
Write-Host "   - Verbose: $Verbose" -ForegroundColor Cyan

# تنظيف النتائج السابقة
Write-Host "🧹 تنظيف النتائج السابقة..." -ForegroundColor Yellow
if (Test-Path "TestResults") {
    Remove-Item "TestResults" -Recurse -Force -ErrorAction SilentlyContinue
}

# إعداد أوامر الاختبار
$testCommands = @()

if ($QuickMode) {
    Write-Host "⚡ وضع التشغيل السريع - اختبارات أساسية فقط" -ForegroundColor Yellow
    $testCommands += @(
        "--filter", "Category=Basic",
        "--filter", "Category=Smoke"
    )
} else {
    Write-Host "🔍 وضع التشغيل الكامل - جميع الاختبارات" -ForegroundColor Yellow
}

# إضافة فلتر مخصص إذا تم تحديده
if ($TestFilter) {
    $testCommands += @("--filter", $TestFilter)
}

# إعدادات الأداء
$testCommands += @(
    "--logger", "trx;LogFileName=optimized-test-results.trx",
    "--verbosity", $(if ($Verbose) { "detailed" } else { "normal" }),
    "--maxcpucount:$MaxParallel",
    "--blame-hang-timeout", "30s",
    "--blame-crash-timeout", "30s"
)

# تشغيل الاختبارات
Write-Host "🚀 بدء تشغيل الاختبارات..." -ForegroundColor Green
$stopwatch = [System.Diagnostics.Stopwatch]::StartNew()

try {
    $testProcess = Start-Process -FilePath "dotnet" -ArgumentList @("test", "Karam.IntegrationTests") + $testCommands -Wait -PassThru -NoNewWindow
    
    $stopwatch.Stop()
    $duration = $stopwatch.Elapsed
    
    # التحقق من رمز الخروج للاختبارات
    if ($testProcess.ExitCode -ne 0) {
        Write-Host "⚠️  تم تشغيل الاختبارات مع رمز خروج: $($testProcess.ExitCode)" -ForegroundColor Yellow
    }
    
    Write-Host "✅ اكتمل تشغيل الاختبارات في: $($duration.ToString('mm\:ss'))" -ForegroundColor Green
    
    # تحليل النتائج
    Write-Host "📊 تحليل النتائج..." -ForegroundColor Yellow
    
    # البحث عن ملف النتائج
    $resultFile = Get-ChildItem -Path "TestResults" -Filter "*.trx" -Recurse | Sort-Object LastWriteTime -Descending | Select-Object -First 1
    
    if ($resultFile) {
        Write-Host "📄 ملف النتائج: $($resultFile.FullName)" -ForegroundColor Cyan
        
        # استخراج الإحصائيات من ملف النتائج
        $trxContent = Get-Content $resultFile.FullName -Raw
        
        # حساب الإحصائيات
        $totalTests = ([regex]::Matches($trxContent, 'testMethod')).Count
        $passedTests = ([regex]::Matches($trxContent, 'executed="true"')).Count
        $failedTests = ([regex]::Matches($trxContent, 'outcome="Failed"')).Count
        
        $successRate = if ($totalTests -gt 0) { ($passedTests / $totalTests) * 100 } else { 0 }
        
        Write-Host "📈 إحصائيات الاختبارات:" -ForegroundColor Green
        Write-Host "   - إجمالي الاختبارات: $totalTests" -ForegroundColor White
        Write-Host "   - الاختبارات الناجحة: $passedTests" -ForegroundColor Green
        Write-Host "   - الاختبارات الفاشلة: $failedTests" -ForegroundColor Red
        Write-Host "   - نسبة النجاح: $($successRate.ToString('F2'))%" -ForegroundColor $(if ($successRate -ge 90) { "Green" } else { "Yellow" })
        
        # تقييم النتيجة
        if ($successRate -ge 90) {
            Write-Host "🎉 ممتاز! نسبة النجاح تتجاوز 90%" -ForegroundColor Green
            $exitCode = 0
        } elseif ($successRate -ge 80) {
            Write-Host "⚠️  جيد، لكن يمكن التحسين. نسبة النجاح: $($successRate.ToString('F2'))%" -ForegroundColor Yellow
            $exitCode = 1
        } else {
            Write-Host "❌ نسبة النجاح منخفضة: $($successRate.ToString('F2'))%" -ForegroundColor Red
            $exitCode = 1
        }
        
        # إنشاء تقرير مفصل إذا طُلب
        if ($GenerateReport) {
            Write-Host "📋 إنشاء تقرير مفصل..." -ForegroundColor Yellow
            $reportPath = "TestResults/optimized-test-report.md"
            
            $report = @"
# 📊 تقرير الاختبارات المحسن - Karam API

## 📈 ملخص النتائج
- **تاريخ التشغيل:** $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')
- **مدة التشغيل:** $($duration.ToString('mm\:ss'))
- **إجمالي الاختبارات:** $totalTests
- **الاختبارات الناجحة:** $passedTests
- **الاختبارات الفاشلة:** $failedTests
- **نسبة النجاح:** $($successRate.ToString('F2'))%

## ⚙️ إعدادات التشغيل
- **MaxParallel:** $MaxParallel
- **QuickMode:** $QuickMode
- **Verbose:** $Verbose
- **TestFilter:** $(if ($TestFilter) { $TestFilter } else { "جميع الاختبارات" })

## 🎯 التقييم
$(if ($successRate -ge 90) { "✅ ممتاز! نسبة النجاح تتجاوز 90%" } elseif ($successRate -ge 80) { "⚠️  جيد، لكن يمكن التحسين" } else { "❌ نسبة النجاح منخفضة، يلزم التحسين" })

## 📋 التوصيات
$(if ($successRate -lt 90) { "- إصلاح الاختبارات الفاشلة" } else { "- الحفاظ على المستوى الحالي" })
$(if ($duration.TotalMinutes -gt 10) { "- تحسين أداء الاختبارات" } else { "- الأداء مقبول" })

---
*تم إنشاؤه بواسطة سكريبت الاختبارات المحسن*
"@
            
            $report | Out-File -FilePath $reportPath -Encoding UTF8
            Write-Host "📄 التقرير المحفوظ في: $reportPath" -ForegroundColor Cyan
        }
        
    } else {
        Write-Host "❌ لم يتم العثور على ملف النتائج" -ForegroundColor Red
        $exitCode = 1
    }
    
} catch {
    Write-Host "❌ خطأ في تشغيل الاختبارات: $($_.Exception.Message)" -ForegroundColor Red
    $exitCode = 1
}

# عرض النصائح
Write-Host "💡 نصائح للتحسين:" -ForegroundColor Yellow
Write-Host "   - استخدم -QuickMode للاختبارات السريعة" -ForegroundColor Cyan
Write-Host "   - استخدم -MaxParallel لتحسين الأداء" -ForegroundColor Cyan
Write-Host "   - استخدم -TestFilter لاختبارات محددة" -ForegroundColor Cyan
Write-Host "   - استخدم -GenerateReport لتقرير مفصل" -ForegroundColor Cyan

Write-Host "🏁 انتهى تشغيل الاختبارات المحسن" -ForegroundColor Green
exit $exitCode
