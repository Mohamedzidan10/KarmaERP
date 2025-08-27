# إصلاح المشكلة الأمنية في CompaniesController

## 🚨 المشكلة الحالية
CompaniesController غير محمي بالمصادقة، مما يسمح لأي شخص بالوصول لبيانات الشركات وتعديلها.

## 🔒 الحل المقترح

### 1. إضافة Authorization Attributes

```csharp
[ApiController]
[Route("api/[controller]")]
[Produces("application/json")]
[Authorize] // ✅ إضافة هذا
public class CompaniesController : ControllerBase
{
    // بقية الكود...

    /// <summary>
    /// جلب جميع الشركات - قراءة فقط
    /// </summary>
    [HttpGet]
    [Authorize(Policy = Permissions.Companies.View)] // أو مجرد [Authorize]
    public async Task<ActionResult<PaginatedResponse<CompanyDto>>> GetAll([FromQuery] GetAllCompaniesQuery query)

    /// <summary>
    /// إنشاء شركة جديدة - صلاحيات إدارية
    /// </summary>
    [HttpPost]
    [Authorize(Policy = "RequireAdminRole")] 
    public async Task<ActionResult<CompanyDto>> Create([FromBody] CreateCompanyCommand command)

    /// <summary>
    /// تحديث شركة - صلاحيات إدارية
    /// </summary>
    [HttpPut("{id:guid}")]
    [Authorize(Policy = "RequireAdminRole")]
    public async Task<ActionResult<CompanyDto>> Update([Required] Guid id, [FromBody] UpdateCompanyCommand command)

    /// <summary>
    /// حذف شركة - صلاحيات إدارية
    /// </summary>
    [HttpDelete("{id:guid}")]
    [Authorize(Policy = "RequireAdminRole")]
    public async Task<ActionResult> Delete([Required] Guid id)
}
```

### 2. مستويات الحماية المقترحة

| العملية | مستوى الحماية | السبب |
|---------|---------------|--------|
| **GET (قراءة)** | `[Authorize]` | المستخدمين المصادق عليهم فقط |
| **POST (إنشاء)** | `[Authorize(Policy = "RequireAdminRole")]` | عملية حساسة |
| **PUT (تعديل)** | `[Authorize(Policy = "RequireAdminRole")]` | عملية حساسة |
| **DELETE (حذف)** | `[Authorize(Policy = "RequireAdminRole")]` | عملية خطيرة |
| **رفع الشعار** | `[Authorize(Policy = "RequireAdminRole")]` | رفع ملفات للخادم |

### 3. التطبيق الفوري

يجب تطبيق هذا الإصلاح **فوراً** لأنه:
- ✅ يحمي البيانات الحساسة
- ✅ يمنع التلاعب غير المصرح به
- ✅ يوافق معايير الأمان
- ✅ يجعل النظام متسق مع باقي Controllers

### 4. اختبار الإصلاح

بعد التطبيق، يجب تحديث Integration Tests:
- اختبار أن الوصول بدون مصادقة يُرجع 401
- اختبار أن المستخدمين العاديين يمكنهم القراءة فقط
- اختبار أن الإداريين يمكنهم جميع العمليات
