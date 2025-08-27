# 👨‍💻 دليل المطور - Karam ERP API
## Comprehensive Developer Guide

---

## 📋 جدول المحتويات / Table of Contents

1. [🚀 البدء السريع / Quick Start](#quick-start)
2. [🔧 الإعداد والتكوين / Setup & Configuration](#setup)
3. [🔐 المصادقة والأمان / Authentication & Security](#authentication)
4. [📊 جداول API Endpoints](#endpoints-table)
5. [💾 قواعد البيانات / Database](#database)
6. [🧪 الاختبار / Testing](#testing)
7. [📚 أمثلة الكود / Code Examples](#code-examples)
8. [❌ معالجة الأخطاء / Error Handling](#error-handling)
9. [🔗 المكتبات والأدوات / SDKs & Tools](#sdks-tools)

---

## 🚀 البدء السريع / Quick Start {#quick-start}

### 1. متطلبات النظام / System Requirements

| التقنية / Technology | الإصدار / Version | المطلوب / Required |
|----------------------|-------------------|-------------------|
| **.NET** | 8.0+ | ✅ Required |
| **SQL Server** | 2019+ | ✅ Required |
| **Redis** | 6.0+ | ⚠️ Optional |
| **Docker** | Latest | ⚠️ Optional |

### 2. التشغيل السريع / Quick Run

```bash
# 1. استنساخ المشروع
git clone https://github.com/karam/erp-api.git
cd erp-api

# 2. استعادة الحزم
dotnet restore

# 3. تشغيل Migration
dotnet ef database update --project Karam.Infrastructure

# 4. تشغيل التطبيق
dotnet run --project Karam.API
```

### 3. الوصول لـ Swagger UI

```
🌐 Swagger UI: https://localhost:7001/swagger
📖 API Docs: https://localhost:7001/api-docs
🔍 Health Check: https://localhost:7001/health
```

---

## 🔧 الإعداد والتكوين / Setup & Configuration {#setup}

### ملف التكوين / Configuration File

```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Server=localhost;Database=KaramERP;Trusted_Connection=true;TrustServerCertificate=true;",
    "Redis": "localhost:6379"
  },
  "Jwt": {
    "Key": "your-super-secret-key-here-must-be-very-long",
    "Issuer": "https://karam.com",
    "Audience": "https://karam.com",
    "ExpirationInMinutes": 60
  },
  "Logging": {
    "LogLevel": {
      "Default": "Information",
      "Microsoft.AspNetCore": "Warning"
    }
  }
}
```

### متغيرات البيئة / Environment Variables

```bash
# قاعدة البيانات
export CONNECTIONSTRINGS__DEFAULTCONNECTION="Server=localhost;Database=KaramERP;..."

# JWT
export JWT__KEY="your-secret-key"
export JWT__ISSUER="https://your-domain.com"

# التطوير
export ASPNETCORE_ENVIRONMENT="Development"
export ASPNETCORE_URLS="https://localhost:7001;http://localhost:7000"
```

---

## 🔐 المصادقة والأمان / Authentication & Security {#authentication}

### نظام JWT Token

#### 1. الحصول على Token

```javascript
// JavaScript Example
const loginResponse = await fetch('/api/users/authenticate', {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json'
  },
  body: JSON.stringify({
    userNameOrEmail: 'admin',
    password: 'admin123'
  })
});

const { token, user } = await loginResponse.json();
```

#### 2. استخدام Token

```javascript
// في جميع الطلبات
const apiResponse = await fetch('/api/users', {
  headers: {
    'Authorization': `Bearer ${token}`,
    'Content-Type': 'application/json'
  }
});
```

### نظام الأدوار والصلاحيات

| الدور / Role | الصلاحيات / Permissions | الوصف / Description |
|-------------|-------------------------|-------------------|
| **SuperAdmin** | جميع الصلاحيات | مدير النظام الأعلى |
| **Admin** | إدارة الشركة | مدير الشركة |
| **Manager** | إدارة القسم | مدير القسم |
| **Employee** | العمليات الأساسية | موظف عادي |
| **Guest** | القراءة فقط | زائر |

---

## 📊 جداول API Endpoints {#endpoints-table}

### 👥 Users Management / إدارة المستخدمين

| Endpoint | Method | Auth | Description | Request | Response |
|----------|--------|------|-------------|---------|----------|
| `/api/users/authenticate` | POST | ❌ | تسجيل الدخول | [LoginDto](#logindto) | [AuthResponse](#authresponse) |
| `/api/users` | GET | ✅ | جلب المستخدمين | Query params | [PaginatedUsers](#paginatedusers) |
| `/api/users/{id}` | GET | ✅ | جلب مستخدم | ID in URL | [UserDto](#userdto) |
| `/api/users` | POST | 👑 Admin | إنشاء مستخدم | [CreateUserDto](#createuserdto) | [UserDto](#userdto) |
| `/api/users/{id}` | PUT | 👑 Admin | تحديث مستخدم | [UpdateUserDto](#updateuserdto) | [UserDto](#userdto) |
| `/api/users/{id}` | DELETE | 👑 Admin | حذف مستخدم | ID in URL | `204 No Content` |
| `/api/users/{id}/change-password` | POST | ✅ | تغيير كلمة المرور | [ChangePasswordDto](#changepassworddto) | Success message |

### 🏢 Companies Management / إدارة الشركات

| Endpoint | Method | Auth | Description | Request | Response |
|----------|--------|------|-------------|---------|----------|
| `/api/companies` | GET | ✅ | جلب الشركات | Query params | [PaginatedCompanies](#paginatedcompanies) |
| `/api/companies/{id}` | GET | ✅ | جلب شركة | ID in URL | [CompanyDto](#companydto) |
| `/api/companies` | POST | 👑 Admin | إنشاء شركة | [CreateCompanyDto](#createcompanydto) | [CompanyDto](#companydto) |
| `/api/companies/{id}` | PUT | 👑 Admin | تحديث شركة | [UpdateCompanyDto](#updatecompanydto) | [CompanyDto](#companydto) |
| `/api/companies/{id}` | DELETE | 👑 Admin | حذف شركة | ID in URL | `204 No Content` |
| `/api/companies/check-name` | GET | ✅ | فحص توفر الاسم | `name` query | [AvailabilityDto](#availabilitydto) |
| `/api/companies/{id}/logo` | POST | 👑 Admin | رفع الشعار | Multipart file | Success message |

### 🔐 Roles & Permissions / الأدوار والصلاحيات

| Endpoint | Method | Auth | Description | Request | Response |
|----------|--------|------|-------------|---------|----------|
| `/api/roles` | GET | ✅ | جلب الأدوار | Query params | [PaginatedRoles](#paginatedroles) |
| `/api/roles/{id}` | GET | ✅ | جلب دور | ID in URL | [RoleDto](#roledto) |
| `/api/roles` | POST | 👑 Admin | إنشاء دور | [CreateRoleDto](#createroledto) | [RoleDto](#roledto) |
| `/api/roles/{id}` | PUT | 👑 Admin | تحديث دور | [UpdateRoleDto](#updateroledto) | [RoleDto](#roledto) |
| `/api/roles/{id}` | DELETE | 👑 Admin | حذف دور | ID in URL | `204 No Content` |
| `/api/permissions` | GET | ✅ | جلب الصلاحيات | Query params | [PaginatedPermissions](#paginatedpermissions) |

### 🔔 Notifications / الإشعارات

| Endpoint | Method | Auth | Description | Request | Response |
|----------|--------|------|-------------|---------|----------|
| `/api/notifications` | GET | ✅ | جلب الإشعارات | Query params | [PaginatedNotifications](#paginatednotifications) |
| `/api/notifications/{id}` | GET | ✅ | جلب إشعار | ID in URL | [NotificationDto](#notificationdto) |
| `/api/notifications/{id}/read` | PUT | ✅ | تمييز كمقروء | ID in URL | Success message |
| `/api/notifications/{id}` | DELETE | ✅ | حذف إشعار | ID in URL | `204 No Content` |
| `/api/notifications/mark-all-read` | POST | ✅ | تمييز الكل كمقروء | Empty body | Success message |

### 📊 Reports / التقارير

| Endpoint | Method | Auth | Description | Request | Response |
|----------|--------|------|-------------|---------|----------|
| `/api/reports/users` | GET | 👑 Admin | تقرير المستخدمين | Date range | [UsersReport](#usersreport) |
| `/api/reports/companies` | GET | 👑 Admin | تقرير الشركات | Query params | [CompaniesReport](#companiesreport) |
| `/api/reports/activities` | GET | 👑 Admin | تقرير الأنشطة | Date range | [ActivitiesReport](#activitiesreport) |
| `/api/reports/performance` | GET | 👑 Admin | تقرير الأداء | Time range | [PerformanceReport](#performancereport) |

### 📋 Audit Logs / سجلات التدقيق

| Endpoint | Method | Auth | Description | Request | Response |
|----------|--------|------|-------------|---------|----------|
| `/api/auditlogs` | GET | 👑 Admin | جلب السجلات | Query params | [PaginatedAuditLogs](#paginatedauditlogs) |
| `/api/auditlogs/{id}` | GET | 👑 Admin | جلب سجل | ID in URL | [AuditLogDto](#auditlogdto) |
| `/api/auditlogs/user/{userId}` | GET | 👑 Admin | سجلات مستخدم | User ID | [PaginatedAuditLogs](#paginatedauditlogs) |

### 📈 Performance / مراقبة الأداء

| Endpoint | Method | Auth | Description | Request | Response |
|----------|--------|------|-------------|---------|----------|
| `/api/performance/metrics` | GET | 👑 Admin | مقاييس الأداء | None | [PerformanceMetrics](#performancemetrics) |
| `/api/performance/health` | GET | ✅ | فحص الصحة | None | [HealthCheck](#healthcheck) |
| `/api/performance/database` | GET | 👑 Admin | أداء قاعدة البيانات | None | [DatabaseMetrics](#databasemetrics) |

### 🌐 Localization / التوطين

| Endpoint | Method | Auth | Description | Request | Response |
|----------|--------|------|-------------|---------|----------|
| `/api/localization/languages` | GET | ❌ | اللغات المدعومة | None | [SupportedLanguages](#supportedlanguages) |
| `/api/localization/{language}` | GET | ❌ | ترجمات اللغة | Language code | [Translations](#translations) |
| `/api/localization/translate` | POST | ✅ | ترجمة نص | [TranslateRequest](#translaterequest) | [TranslateResponse](#translateresponse) |

---

## 💾 قواعد البيانات / Database {#database}

### مخطط قاعدة البيانات / Database Schema

```mermaid
erDiagram
    Users ||--o{ UserRoles : has
    Users }o--|| Companies : belongs_to
    Roles ||--o{ UserRoles : has
    Roles ||--o{ RolePermissions : has
    Permissions ||--o{ RolePermissions : has
    Users ||--o{ Notifications : receives
    Users ||--o{ AuditLogs : creates
    
    Users {
        uuid Id PK
        string UserName
        string Email
        string FirstName
        string LastName
        string PasswordHash
        uuid CompanyId FK
        bool IsActive
        datetime CreatedDate
    }
    
    Companies {
        uuid Id PK
        string Name
        string CompanyCode
        string Description
        string CompanyEmail
        bool IsActive
        datetime CreatedDate
    }
    
    Roles {
        uuid Id PK
        string Name
        string Description
        datetime CreatedDate
    }
    
    Permissions {
        uuid Id PK
        string Name
        string Description
    }
```

### Migration Commands

```bash
# إنشاء migration جديد
dotnet ef migrations add "InitialCreate" --project Karam.Infrastructure --startup-project Karam.API

# تطبيق التغييرات
dotnet ef database update --project Karam.Infrastructure --startup-project Karam.API

# التراجع عن migration
dotnet ef database update PreviousMigration --project Karam.Infrastructure --startup-project Karam.API

# إنشاء script SQL
dotnet ef migrations script --project Karam.Infrastructure --startup-project Karam.API
```

---

## 🧪 الاختبار / Testing {#testing}

### تشغيل الاختبارات

```bash
# جميع الاختبارات
dotnet test

# اختبارات الوحدة فقط
dotnet test --filter Category=Unit

# اختبارات التكامل فقط
dotnet test --filter Category=Integration

# مع تقرير التغطية
dotnet test --collect:"XPlat Code Coverage"
```

### بيئة الاختبار

```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Server=(localdb)\\mssqllocaldb;Database=KaramERP_Test;Trusted_Connection=true;"
  },
  "Jwt": {
    "Key": "test-key-for-integration-tests-only",
    "Issuer": "test",
    "Audience": "test",
    "ExpirationInMinutes": 60
  }
}
```

---

## 📚 أمثلة الكود / Code Examples {#code-examples}

### مثال C# Client

```csharp
public class KaramApiClient
{
    private readonly HttpClient _httpClient;
    private string? _token;

    public KaramApiClient(string baseUrl)
    {
        _httpClient = new HttpClient { BaseAddress = new Uri(baseUrl) };
    }

    public async Task<bool> LoginAsync(string username, string password)
    {
        var loginRequest = new { userNameOrEmail = username, password };
        var response = await _httpClient.PostAsJsonAsync("/api/users/authenticate", loginRequest);
        
        if (response.IsSuccessStatusCode)
        {
            var result = await response.Content.ReadFromJsonAsync<LoginResponse>();
            _token = result?.Token;
            _httpClient.DefaultRequestHeaders.Authorization = 
                new System.Net.Http.Headers.AuthenticationHeaderValue("Bearer", _token);
            return true;
        }
        return false;
    }

    public async Task<UserDto[]> GetUsersAsync(int page = 1, int pageSize = 10)
    {
        var response = await _httpClient.GetAsync($"/api/users?page={page}&pageSize={pageSize}");
        response.EnsureSuccessStatusCode();
        
        var result = await response.Content.ReadFromJsonAsync<PaginatedResponse<UserDto>>();
        return result?.Data ?? Array.Empty<UserDto>();
    }
}

// Usage
var client = new KaramApiClient("https://api.karam.com");
await client.LoginAsync("admin", "password");
var users = await client.GetUsersAsync();
```

### مثال JavaScript Client

```javascript
class KaramApiClient {
    constructor(baseUrl) {
        this.baseUrl = baseUrl;
        this.token = null;
    }

    async login(username, password) {
        const response = await fetch(`${this.baseUrl}/api/users/authenticate`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ userNameOrEmail: username, password })
        });

        if (response.ok) {
            const result = await response.json();
            this.token = result.token;
            return true;
        }
        return false;
    }

    async apiCall(endpoint, options = {}) {
        const headers = {
            'Content-Type': 'application/json',
            ...options.headers
        };

        if (this.token) {
            headers.Authorization = `Bearer ${this.token}`;
        }

        const response = await fetch(`${this.baseUrl}${endpoint}`, {
            ...options,
            headers
        });

        if (!response.ok) {
            throw new Error(`API Error: ${response.status} ${response.statusText}`);
        }

        return response.json();
    }

    async getUsers(page = 1, pageSize = 10) {
        return this.apiCall(`/api/users?page=${page}&pageSize=${pageSize}`);
    }

    async createUser(userData) {
        return this.apiCall('/api/users', {
            method: 'POST',
            body: JSON.stringify(userData)
        });
    }
}

// Usage
const client = new KaramApiClient('https://api.karam.com');
await client.login('admin', 'password');
const users = await client.getUsers();
```

### مثال Python Client

```python
import requests
from typing import Optional, Dict, Any

class KaramApiClient:
    def __init__(self, base_url: str):
        self.base_url = base_url.rstrip('/')
        self.session = requests.Session()
        self.token: Optional[str] = None
    
    def login(self, username: str, password: str) -> bool:
        """تسجيل الدخول والحصول على JWT token"""
        response = self.session.post(
            f"{self.base_url}/api/users/authenticate",
            json={"userNameOrEmail": username, "password": password}
        )
        
        if response.status_code == 200:
            data = response.json()
            self.token = data.get('token')
            self.session.headers.update({
                'Authorization': f'Bearer {self.token}'
            })
            return True
        return False
    
    def get_users(self, page: int = 1, page_size: int = 10) -> Dict[str, Any]:
        """جلب قائمة المستخدمين"""
        response = self.session.get(
            f"{self.base_url}/api/users",
            params={"page": page, "pageSize": page_size}
        )
        response.raise_for_status()
        return response.json()
    
    def create_user(self, user_data: Dict[str, Any]) -> Dict[str, Any]:
        """إنشاء مستخدم جديد"""
        response = self.session.post(
            f"{self.base_url}/api/users",
            json=user_data
        )
        response.raise_for_status()
        return response.json()

# Usage
client = KaramApiClient('https://api.karam.com')
client.login('admin', 'password')
users = client.get_users()
```

---

## ❌ معالجة الأخطاء / Error Handling {#error-handling}

### أنواع الأخطاء الشائعة

```typescript
interface ApiError {
  error: {
    code: string;
    message: string;
    details?: any;
  };
  timestamp: string;
  path: string;
}

// أمثلة الأخطاء
const errorTypes = {
  // 400 Bad Request
  VALIDATION_ERROR: {
    code: "VALIDATION_ERROR",
    message: "خطأ في التحقق من صحة البيانات",
    details: {
      email: ["صيغة البريد الإلكتروني غير صحيحة"],
      password: ["كلمة المرور قصيرة جداً"]
    }
  },
  
  // 401 Unauthorized
  UNAUTHORIZED: {
    code: "UNAUTHORIZED",
    message: "رمز المصادقة مطلوب"
  },
  
  // 403 Forbidden
  FORBIDDEN: {
    code: "FORBIDDEN",
    message: "ليس لديك صلاحية للوصول"
  },
  
  // 404 Not Found
  NOT_FOUND: {
    code: "NOT_FOUND",
    message: "المورد غير موجود"
  },
  
  // 429 Too Many Requests
  RATE_LIMIT_EXCEEDED: {
    code: "RATE_LIMIT_EXCEEDED",
    message: "تجاوزت الحد المسموح من الطلبات",
    retryAfter: 60
  }
};
```

### مثال معالجة الأخطاء

```javascript
async function handleApiCall(apiFunction) {
    try {
        return await apiFunction();
    } catch (error) {
        if (error.response) {
            const { status, data } = error.response;
            
            switch (status) {
                case 400:
                    console.error('خطأ في البيانات:', data.error.details);
                    break;
                case 401:
                    console.error('يجب تسجيل الدخول أولاً');
                    // إعادة توجيه لصفحة تسجيل الدخول
                    break;
                case 403:
                    console.error('ليس لديك صلاحية للوصول');
                    break;
                case 404:
                    console.error('المورد غير موجود');
                    break;
                case 429:
                    console.error('تجاوزت الحد المسموح، حاول مرة أخرى بعد:', data.error.retryAfter, 'ثانية');
                    break;
                default:
                    console.error('خطأ غير متوقع:', data.error.message);
            }
        } else {
            console.error('خطأ في الشبكة:', error.message);
        }
        throw error;
    }
}
```

---

## 🔗 المكتبات والأدوات / SDKs & Tools {#sdks-tools}

### Official SDKs

| اللغة / Language | حزمة / Package | التثبيت / Installation |
|------------------|----------------|----------------------|
| **JavaScript/TypeScript** | `@karam/api-client` | `npm install @karam/api-client` |
| **C# .NET** | `Karam.ApiClient` | `dotnet add package Karam.ApiClient` |
| **Python** | `karam-api-client` | `pip install karam-api-client` |
| **PHP** | `karam/api-client` | `composer require karam/api-client` |

### Development Tools

| الأداة / Tool | الوصف / Description | الرابط / Link |
|---------------|-------------------|---------------|
| **Postman Collection** | مجموعة طلبات جاهزة | [تحميل](./Karam_ERP_API.postman_collection.json) |
| **OpenAPI Spec** | مواصفات OpenAPI 3.0 | `/swagger/v1/swagger.json` |
| **Insomnia Collection** | مجموعة للـ Insomnia | تصدير من Swagger |
| **VS Code Extension** | ملحق لـ Visual Studio Code | في السوق قريباً |

### Testing Tools

```bash
# Newman (Postman CLI)
npm install -g newman
newman run Karam_ERP_API.postman_collection.json --environment env.json

# HTTPie
http POST https://api.karam.com/api/users/authenticate \
  userNameOrEmail=admin \
  password=admin123

# cURL
curl -X POST "https://api.karam.com/api/users/authenticate" \
     -H "Content-Type: application/json" \
     -d '{"userNameOrEmail":"admin","password":"admin123"}'
```

---

## 🔄 Versioning & Updates / الإصدارات والتحديثات

### استراتيجية الإصدارات

- **Major Version**: تغييرات جذرية غير متوافقة
- **Minor Version**: ميزات جديدة متوافقة
- **Patch Version**: إصلاحات وتحسينات

### الإصدار الحالي: v1.0

```json
{
  "version": "1.0.0",
  "releaseDate": "2024-01-15",
  "status": "stable",
  "endpoints": 45,
  "deprecatedEndpoints": [],
  "newFeatures": [
    "JWT Authentication",
    "Role-based Authorization",
    "Comprehensive Audit Logging",
    "Multi-language Support"
  ]
}
```

---

## 📞 الدعم والمساعدة / Support & Help

### قنوات الدعم

| القناة / Channel | الاستخدام / Usage | الرابط / Link |
|------------------|------------------|---------------|
| **📧 البريد الإلكتروني** | الدعم الفني | api-support@karam.com |
| **📚 الوثائق** | المراجع والأدلة | https://docs.karam.com |
| **🐛 تقارير الأخطاء** | GitHub Issues | https://github.com/karam/erp-api/issues |
| **💬 المجتمع** | Discord/Slack | https://discord.gg/karam |
| **📺 الفيديوهات** | دروس تعليمية | https://youtube.com/karamdev |

### الأسئلة الشائعة

**س: كيف أجدد الـ JWT token؟**
ج: حالياً يجب تسجيل الدخول مرة أخرى. سيتم إضافة refresh token في الإصدار القادم.

**س: هل يدعم API الـ GraphQL؟**
ج: حالياً REST API فقط. GraphQL قيد الدراسة للإصدارات المستقبلية.

**س: ما هو الحد الأقصى لحجم الملفات المرفوعة؟**
ج: 10 ميجابايت للملف الواحد، قابل للتكوين في إعدادات الخادم.

---

## 📋 Data Models / نماذج البيانات

### LoginDto {#logindto}
```json
{
  "userNameOrEmail": "string",
  "password": "string"
}
```

### AuthResponse {#authresponse}
```json
{
  "token": "string",
  "user": {
    "id": "guid",
    "userName": "string",
    "email": "string",
    "firstName": "string",
    "lastName": "string",
    "roles": ["string"]
  }
}
```

### UserDto {#userdto}
```json
{
  "id": "guid",
  "userName": "string",
  "email": "string",
  "firstName": "string",
  "lastName": "string",
  "companyId": "guid",
  "company": {
    "id": "guid",
    "name": "string",
    "companyCode": "string"
  },
  "isActive": "boolean",
  "language": "string",
  "twoFactorEnabled": "boolean",
  "lastLoginAt": "datetime",
  "roles": [
    {
      "id": "guid",
      "name": "string",
      "description": "string"
    }
  ],
  "createdDate": "datetime"
}
```

---

*📅 آخر تحديث: يناير 2024*
*📖 الإصدار: v1.0*
*👨‍💻 فريق التطوير: Karam Development Team*
