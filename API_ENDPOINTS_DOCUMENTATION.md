# 📊 دليل API Endpoints الشامل - Karam ERP System
## Comprehensive API Endpoints Documentation

---

## 🚀 معلومات عامة / General Information

| المعلومة / Information | القيمة / Value |
|----------------------|----------------|
| **Base URL** | `https://api.karam.com` |
| **API Version** | `v1.0` |
| **Authentication** | `Bearer JWT Token` |
| **Content-Type** | `application/json` |
| **Documentation** | `https://api.karam.com/swagger` |

---

## 🔐 Authentication

### JWT Token Authentication
```http
Authorization: Bearer {your_jwt_token}
```

**احصل على Token من:**
```http
POST /api/users/authenticate
Content-Type: application/json

{
  "userNameOrEmail": "admin",
  "password": "your_password"
}
```

**استجابة نموذجية:**
```json
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "id": "uuid",
    "userName": "admin",
    "email": "admin@example.com",
    "roles": ["Admin"]
  }
}
```

---

## 👥 Users Management / إدارة المستخدمين

### جدول Endpoints المستخدمين

| Method | Endpoint | الوصف / Description | المطلوب / Auth Required | Response Code |
|--------|----------|-------------------|----------------------|---------------|
| `POST` | `/api/users` | إنشاء مستخدم جديد | ✅ Admin | `201` Created |
| `GET` | `/api/users/{id}` | جلب مستخدم بالمعرف | ✅ Bearer | `200` OK |
| `GET` | `/api/users` | جلب جميع المستخدمين | ✅ Bearer | `200` OK |
| `PUT` | `/api/users/{id}` | تحديث مستخدم | ✅ Admin | `200` OK |
| `DELETE` | `/api/users/{id}` | حذف مستخدم | ✅ Admin | `204` No Content |
| `POST` | `/api/users/authenticate` | تسجيل الدخول | ❌ Public | `200` OK |
| `POST` | `/api/users/assign-roles` | تعيين أدوار للمستخدم | ✅ Bearer | `200` OK |
| `POST` | `/api/users/{id}/remove-roles` | إزالة أدوار من المستخدم | ✅ Bearer | `200` OK |

### 📝 أمثلة JSON للمستخدمين

#### 1. إنشاء مستخدم جديد
```http
POST /api/users
Authorization: Bearer {admin_token}
Content-Type: application/json
```

**Request Body:**
```json
{
  "userName": "john.doe",
  "email": "john.doe@company.com",
  "firstName": "John",
  "lastName": "Doe",
  "password": "SecurePassword123!",
  "roleIds": [
    "uuid-role-id-1",
    "uuid-role-id-2"
  ]
}
```

**Response (201 Created):**
```json
{
  "id": "uuid-user-id",
  "userName": "john.doe",
  "email": "john.doe@company.com",
  "firstName": "John",
  "lastName": "Doe",
  "isActive": true,
  "twoFactorEnabled": false,
  "companyId": "uuid-company-id",
  "companyName": "شركة المثال",
  "companyCode": "COMP001",
  "createdAt": "2024-01-15T10:30:00Z",
  "updatedAt": null,
  "roles": [
    {
      "id": "uuid-role-id",
      "name": "Employee",
      "description": "موظف عادي",
      "permissions": ["Users.View", "Companies.View"]
    }
  ]
}
```

#### 2. جلب مستخدم بالمعرف
```http
GET /api/users/{user-id}
Authorization: Bearer {token}
```

**Response (200 OK):**
```json
{
  "id": "uuid-user-id",
  "userName": "john.doe",
  "email": "john.doe@company.com",
  "firstName": "John",
  "lastName": "Doe",
  "companyId": "uuid-company-id",
  "company": {
    "id": "uuid-company-id",
    "name": "شركة المثال",
    "companyCode": "COMP001"
  },
  "isActive": true,
  "language": "ar",
  "twoFactorEnabled": false,
  "lastLoginAt": "2024-01-15T08:30:00Z",
  "roles": [
    {
      "id": "uuid-role-id",
      "name": "Employee",
      "description": "موظف عادي"
    }
  ]
}
```

#### 3. تسجيل الدخول
```http
POST /api/users/authenticate
Content-Type: application/json
```

**Request Body:**
```json
{
  "userNameOrEmail": "john.doe",
  "password": "SecurePassword123!"
}
```

**Response (200 OK):**
```json
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiJ1dWlkLXVzZXItaWQiLCJ1bmlxdWVfbmFtZSI6ImpvaG4uZG9lIiwicm9sZSI6IkVtcGxveWVlIiwiZXhwIjoxNzA1MzU2MDAwfQ...",
  "user": {
    "id": "uuid-user-id",
    "userName": "john.doe",
    "email": "john.doe@company.com",
    "firstName": "John",
    "lastName": "Doe",
    "roles": ["Employee"]
  }
}
```

---

## 🏢 Companies Management / إدارة الشركات

### جدول Endpoints الشركات

| Method | Endpoint | الوصف / Description | المطلوب / Auth Required | Response Code |
|--------|----------|-------------------|----------------------|---------------|
| `GET` | `/api/companies` | جلب جميع الشركات | ✅ Bearer | `200` OK |
| `GET` | `/api/companies/{id}` | جلب شركة بالمعرف | ✅ Bearer | `200` OK |
| `POST` | `/api/companies` | إنشاء شركة جديدة | ✅ Admin | `201` Created |
| `PUT` | `/api/companies/{id}` | تحديث شركة | ✅ Admin | `200` OK |
| `DELETE` | `/api/companies/{id}` | حذف شركة | ✅ Admin | `204` No Content |
| `GET` | `/api/companies/check-name` | التحقق من توفر اسم | ✅ Bearer | `200` OK |
| `POST` | `/api/companies/{id}/logo` | رفع شعار الشركة | ✅ Admin | `200` OK |

### 📝 أمثلة JSON للشركات

#### 1. إنشاء شركة جديدة
```http
POST /api/companies
Authorization: Bearer {admin_token}
Content-Type: application/json
```

**Request Body:**
```json
{
  "name": "شركة التكنولوجيا المتقدمة",
  "companyCode": "TECH001",
  "description": "شركة متخصصة في تطوير الحلول التقنية",
  "telephone": "+966501234567",
  "companyEmail": "info@techcompany.com",
  "websiteUrl": "https://www.techcompany.com",
  "addressAr": "الرياض، حي الملك فهد، شارع الملك عبدالعزيز",
  "addressEn": "Riyadh, King Fahd District, King Abdulaziz Street",
  "city": "الرياض",
  "country": "السعودية",
  "postalCode": "12345",
  "crNumber": "1234567890",
  "taxNumber": "TAX123456789",
  "industryType": "تكنولوجيا المعلومات",
  "isActive": true
}
```

**Response (201 Created):**
```json
{
  "id": "uuid-company-id",
  "name": "شركة التكنولوجيا المتقدمة",
  "companyCode": "TECH001",
  "description": "شركة متخصصة في تطوير الحلول التقنية",
  "telephone": "+966501234567",
  "companyEmail": "info@techcompany.com",
  "websiteUrl": "https://www.techcompany.com",
  "addressAr": "الرياض، حي الملك فهد، شارع الملك عبدالعزيز",
  "addressEn": "Riyadh, King Fahd District, King Abdulaziz Street",
  "city": "الرياض",
  "country": "السعودية",
  "postalCode": "12345",
  "crNumber": "1234567890",
  "taxNumber": "TAX123456789",
  "industryType": "تكنولوجيا المعلومات",
  "isActive": true,
  "logoUrl": null,
  "parentCompany": null,
  "createdDate": "2024-01-15T10:30:00Z"
}
```

#### 2. جلب جميع الشركات (مع Pagination)
```http
GET /api/companies?page=1&pageSize=10&search=تكنولوجيا
Authorization: Bearer {token}
```

**Response (200 OK):**
```json
{
  "data": [
    {
      "id": "uuid-company-1",
      "name": "شركة التكنولوجيا المتقدمة",
      "companyCode": "TECH001",
      "description": "شركة متخصصة في تطوير الحلول التقنية",
      "companyEmail": "info@techcompany.com",
      "isActive": true,
      "logoUrl": "https://api.karam.com/uploads/logos/company1.png"
    }
  ],
  "totalCount": 1,
  "pageNumber": 1,
  "pageSize": 10,
  "totalPages": 1,
  "hasPreviousPage": false,
  "hasNextPage": false
}
```

#### 3. التحقق من توفر اسم الشركة
```http
GET /api/companies/check-name?name=شركة التكنولوجيا&excludeId=uuid-to-exclude
Authorization: Bearer {token}
```

**Response (200 OK):**
```json
{
  "available": false,
  "message": "اسم الشركة مستخدم بالفعل"
}
```

---

## 🔐 Roles & Permissions / الأدوار والصلاحيات

### جدول Endpoints الأدوار

| Method | Endpoint | الوصف / Description | المطلوب / Auth Required | Response Code |
|--------|----------|-------------------|----------------------|---------------|
| `GET` | `/api/roles` | جلب جميع الأدوار | ✅ Bearer | `200` OK |
| `GET` | `/api/roles/{id}` | جلب دور بالمعرف | ✅ Bearer | `200` OK |
| `POST` | `/api/roles` | إنشاء دور جديد | ✅ Admin | `201` Created |
| `PUT` | `/api/roles/{id}` | تحديث دور | ✅ Admin | `200` OK |
| `DELETE` | `/api/roles/{id}` | حذف دور | ✅ Admin | `204` No Content |
| `GET` | `/api/permissions` | جلب جميع الصلاحيات | ✅ Bearer | `200` OK |

### 📝 أمثلة JSON للأدوار

#### 1. إنشاء دور جديد
```http
POST /api/roles
Authorization: Bearer {admin_token}
Content-Type: application/json
```

**Request Body:**
```json
{
  "name": "ProjectManager",
  "description": "مدير مشروع",
  "permissionIds": [
    "uuid-permission-1",
    "uuid-permission-2",
    "uuid-permission-3"
  ]
}
```

**Response (201 Created):**
```json
{
  "id": "uuid-role-id",
  "name": "ProjectManager",
  "description": "مدير مشروع",
  "permissions": [
    {
      "id": "uuid-permission-1",
      "name": "Projects.View",
      "description": "عرض المشاريع"
    },
    {
      "id": "uuid-permission-2",
      "name": "Projects.Create",
      "description": "إنشاء مشاريع"
    },
    {
      "id": "uuid-permission-3",
      "name": "Projects.Edit",
      "description": "تعديل المشاريع"
    }
  ],
  "createdDate": "2024-01-15T10:30:00Z"
}
```

#### 2. جلب جميع الصلاحيات
```http
GET /api/permissions?page=1&pageSize=20
Authorization: Bearer {token}
```

**Response (200 OK):**
```json
{
  "data": [
    {
      "id": "uuid-permission-1",
      "name": "Users.View",
      "description": "عرض المستخدمين"
    },
    {
      "id": "uuid-permission-2",
      "name": "Users.Create",
      "description": "إنشاء مستخدمين"
    },
    {
      "id": "uuid-permission-3",
      "name": "Companies.View",
      "description": "عرض الشركات"
    }
  ],
  "totalCount": 25,
  "pageNumber": 1,
  "pageSize": 20,
  "totalPages": 2
}
```

---

## 🔔 Notifications / الإشعارات

### جدول Endpoints الإشعارات

| Method | Endpoint | الوصف / Description | المطلوب / Auth Required | Response Code |
|--------|----------|-------------------|----------------------|---------------|
| `GET` | `/api/notifications` | جلب إشعارات المستخدم | ✅ Bearer | `200` OK |
| `GET` | `/api/notifications/unread-count` | عدد الإشعارات غير المقروءة | ✅ Bearer | `200` OK |
| `GET` | `/api/notifications/{id}` | جلب إشعار بالمعرف | ✅ Bearer | `200` OK |
| `POST` | `/api/notifications` | إنشاء إشعار جديد | ✅ Admin | `201` Created |
| `POST` | `/api/notifications/{id}/mark-as-read` | تمييز إشعار كمقروء | ✅ Bearer | `204` No Content |
| `DELETE` | `/api/notifications` | حذف جميع إشعارات المستخدم | ✅ Bearer | `204` No Content |
| `DELETE` | `/api/notifications/{id}` | حذف إشعار محدد | ✅ Bearer | `204` No Content |

### 📝 أمثلة JSON للإشعارات

#### 1. جلب إشعارات المستخدم
```http
GET /api/notifications?isRead=false&page=1&pageSize=10
Authorization: Bearer {token}
```

**Response (200 OK):**
```json
{
  "data": [
    {
      "id": "uuid-notification-id",
      "message": "تم إنشاء شركة جديدة بنجاح",
      "type": "success",
      "priority": "normal",
      "isRead": false,
      "createdDate": "2024-01-15T10:30:00Z",
      "recipient": {
        "id": "uuid-user-id",
        "userName": "john.doe"
      }
    }
  ],
  "totalCount": 5,
  "pageNumber": 1,
  "pageSize": 10,
  "unreadCount": 3
}
```

#### 2. تمييز إشعار كمقروء
```http
PUT /api/notifications/{notification-id}/read
Authorization: Bearer {token}
```

**Response (200 OK):**
```json
{
  "success": true,
  "message": "تم تمييز الإشعار كمقروء"
}
```

---

## 📊 Reports / التقارير

### جدول Endpoints التقارير

| Method | Endpoint | الوصف / Description | المطلوب / Auth Required | Response Code |
|--------|----------|-------------------|----------------------|---------------|
| `GET` | `/api/reports/user-activity` | تقرير نشاط المستخدمين | ✅ Admin | `200` OK |
| `GET` | `/api/reports/active-users` | تقرير المستخدمين النشطين | ✅ Admin | `200` OK |
| `GET` | `/api/reports/user-registration` | تقرير تسجيل المستخدمين | ✅ Admin | `200` OK |
| `GET` | `/api/reports/users-by-role` | تقرير المستخدمين حسب الدور | ✅ Admin | `200` OK |
| `GET` | `/api/reports/users-by-company` | تقرير المستخدمين حسب الشركة | ✅ Admin | `200` OK |
| `GET` | `/api/reports/role-usage` | تقرير استخدام الأدوار | ✅ Bearer | `200` OK |
| `GET` | `/api/reports/permission-usage` | تقرير استخدام الصلاحيات | ✅ Bearer | `200` OK |
| `GET` | `/api/reports/system-activity` | تقرير نشاط النظام | ✅ Bearer | `200` OK |
| `GET` | `/api/reports/dashboard-statistics` | إحصائيات لوحة التحكم | ✅ Bearer | `200` OK |
| `GET` | `/api/reports/company-statistics` | إحصائيات الشركات | ✅ Bearer | `200` OK |
| `GET` | `/api/reports/performance-metrics` | مقاييس الأداء | ✅ Bearer | `200` OK |
| `GET` | `/api/reports/users/export` | تصدير تقرير المستخدمين | ✅ Admin | File Download |
| `GET` | `/api/reports/audit/export` | تصدير تقرير التدقيق | ✅ Admin | File Download |
| `POST` | `/api/reports/custom` | إنشاء تقرير مخصص | ✅ Admin | `200` OK |

### 📝 أمثلة JSON للتقارير

#### 1. تقرير المستخدمين
```http
GET /api/reports/users?startDate=2024-01-01&endDate=2024-01-31&format=json
Authorization: Bearer {admin_token}
```

**Response (200 OK):**
```json
{
  "reportTitle": "تقرير المستخدمين",
  "generatedDate": "2024-01-15T10:30:00Z",
  "dateRange": {
    "startDate": "2024-01-01",
    "endDate": "2024-01-31"
  },
  "summary": {
    "totalUsers": 45,
    "activeUsers": 42,
    "inactiveUsers": 3,
    "newUsersThisMonth": 8
  },
  "details": [
    {
      "id": "uuid-user-id",
      "userName": "john.doe",
      "email": "john.doe@company.com",
      "company": "شركة التكنولوجيا",
      "lastLoginDate": "2024-01-14T16:45:00Z",
      "isActive": true,
      "roles": ["Employee"]
    }
  ]
}
```

---

## 📈 Performance Monitoring / مراقبة الأداء

### جدول Endpoints الأداء

| Method | Endpoint | الوصف / Description | المطلوب / Auth Required | Response Code |
|--------|----------|-------------------|----------------------|---------------|
| `GET` | `/api/performance/metrics` | مقاييس الأداء العامة | ✅ Admin | `200` OK |
| `GET` | `/api/performance/system-metrics` | مقاييس النظام | ✅ Admin | `200` OK |
| `GET` | `/api/performance/cache/stats` | إحصائيات التخزين المؤقت | ✅ Admin | `200` OK |
| `GET` | `/api/performance/cache-statistics` | إحصائيات Cache (بديل) | ✅ Admin | `200` OK |
| `GET` | `/api/performance/cache/test` | اختبار أداء Cache | ✅ Admin | `200` OK |
| `POST` | `/api/performance/gc/collect` | إجبار تنظيف الذاكرة | ✅ Admin | `200` OK |

### 📝 أمثلة JSON لمراقبة الأداء

#### 1. مقاييس الأداء
```http
GET /api/performance/metrics
Authorization: Bearer {admin_token}
```

**Response (200 OK):**
```json
{
  "serverInfo": {
    "uptime": "72:45:23",
    "cpuUsage": 15.7,
    "memoryUsage": 68.2,
    "diskUsage": 45.1
  },
  "apiMetrics": {
    "totalRequests": 125847,
    "requestsPerMinute": 245,
    "averageResponseTime": 125,
    "errorRate": 0.02
  },
  "databaseMetrics": {
    "connectionCount": 8,
    "queryExecutionTime": 95,
    "cacheHitRatio": 87.5
  }
}
```

---

## 🌐 Localization / الترجمة والتوطين

### جدول Endpoints التوطين

| Method | Endpoint | الوصف / Description | المطلوب / Auth Required | Response Code |
|--------|----------|-------------------|----------------------|---------------|
| `GET` | `/api/localization/current` | جلب اللغة الحالية | ❌ Public | `200` OK |
| `POST` | `/api/localization/change` | تغيير اللغة | ✅ Bearer | `200` OK |
| `GET` | `/api/localization/supported` | جلب اللغات المدعومة | ❌ Public | `200` OK |
| `GET` | `/api/localization/test/{key}` | اختبار الترجمة | ❌ Public | `200` OK |
| `GET` | `/api/localization/cache/stats` | إحصائيات Cache الترجمة | ❌ Public | `200` OK |
| `POST` | `/api/localization/cache/clear` | مسح Cache الترجمة | ✅ Bearer | `200` OK |

### 📝 أمثلة JSON للتوطين

#### 1. جلب اللغات المدعومة
```http
GET /api/localization/languages
```

**Response (200 OK):**
```json
{
  "supportedLanguages": [
    {
      "code": "ar",
      "name": "العربية",
      "englishName": "Arabic",
      "isDefault": true,
      "isRtl": true
    },
    {
      "code": "en",
      "name": "English",
      "englishName": "English",
      "isDefault": false,
      "isRtl": false
    }
  ]
}
```

#### 2. ترجمة نص
```http
POST /api/localization/translate
Authorization: Bearer {token}
Content-Type: application/json
```

**Request Body:**
```json
{
  "text": "Welcome to Karam ERP System",
  "fromLanguage": "en",
  "toLanguage": "ar"
}
```

**Response (200 OK):**
```json
{
  "originalText": "Welcome to Karam ERP System",
  "translatedText": "مرحباً بك في نظام كرم لإدارة الموارد",
  "fromLanguage": "en",
  "toLanguage": "ar",
  "confidence": 0.95
}
```

---

## 📋 Audit Logs / سجلات التدقيق

### جدول Endpoints سجلات التدقيق

| Method | Endpoint | الوصف / Description | المطلوب / Auth Required | Response Code |
|--------|----------|-------------------|----------------------|---------------|
| `GET` | `/api/auditlogs` | جلب سجلات التدقيق | ✅ Admin | `200` OK |
| `GET` | `/api/auditlogs/{id}` | جلب سجل بالمعرف | ✅ Admin | `200` OK |
| `GET` | `/api/auditlogs/user/{userId}` | سجلات مستخدم محدد | ✅ Admin | `200` OK |

### 📝 أمثلة JSON لسجلات التدقيق

#### 1. جلب سجلات التدقيق
```http
GET /api/auditlogs?startDate=2024-01-01&endDate=2024-01-31&action=CREATE&page=1&pageSize=20
Authorization: Bearer {admin_token}
```

**Response (200 OK):**
```json
{
  "data": [
    {
      "id": "uuid-audit-id",
      "userId": "uuid-user-id",
      "userName": "john.doe",
      "action": "CREATE",
      "entityName": "Company",
      "entityId": "uuid-company-id",
      "oldValues": null,
      "newValues": {
        "name": "شركة التكنولوجيا المتقدمة",
        "companyCode": "TECH001"
      },
      "timestamp": "2024-01-15T10:30:00Z",
      "ipAddress": "192.168.1.100",
      "userAgent": "Mozilla/5.0..."
    }
  ],
  "totalCount": 150,
  "pageNumber": 1,
  "pageSize": 20
}
```

---

## ❌ Error Responses / استجابات الأخطاء

### رموز الأخطاء الشائعة

| Status Code | المعنى / Meaning | مثال / Example |
|-------------|-----------------|----------------|
| `400` | Bad Request - طلب غير صحيح | بيانات مفقودة أو غير صحيحة |
| `401` | Unauthorized - غير مصرح | رمز JWT مفقود أو منتهي الصلاحية |
| `403` | Forbidden - غير مسموح | ليس لديك صلاحية للوصول |
| `404` | Not Found - غير موجود | المورد المطلوب غير موجود |
| `422` | Validation Error - خطأ تحقق | فشل في التحقق من صحة البيانات |
| `500` | Internal Server Error - خطأ خادم | خطأ داخلي في الخادم |

### 📝 أمثلة استجابات الأخطاء

#### 1. خطأ المصادقة (401)
```json
{
  "error": {
    "code": "UNAUTHORIZED",
    "message": "رمز المصادقة مطلوب",
    "details": "يجب تضمين رمز JWT في رأس Authorization"
  },
  "timestamp": "2024-01-15T10:30:00Z",
  "path": "/api/users"
}
```

#### 2. خطأ التحقق من صحة البيانات (422)
```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "خطأ في التحقق من صحة البيانات",
    "details": {
      "email": ["صيغة البريد الإلكتروني غير صحيحة"],
      "password": ["كلمة المرور يجب أن تحتوي على 8 أحرف على الأقل"]
    }
  },
  "timestamp": "2024-01-15T10:30:00Z",
  "path": "/api/users"
}
```

#### 3. خطأ عدم العثور على المورد (404)
```json
{
  "error": {
    "code": "NOT_FOUND",
    "message": "المستخدم غير موجود",
    "details": "لا يوجد مستخدم بالمعرف المحدد"
  },
  "timestamp": "2024-01-15T10:30:00Z",
  "path": "/api/users/invalid-uuid"
}
```

---

## 📖 Pagination / ترقيم الصفحات

### معايير الترقيم المستخدمة

| Parameter | الوصف / Description | القيمة الافتراضية / Default | مثال / Example |
|-----------|-------------------|---------------------------|----------------|
| `page` | رقم الصفحة | `1` | `?page=2` |
| `pageSize` | حجم الصفحة | `10` | `?pageSize=20` |
| `search` | نص البحث | `""` | `?search=شركة` |
| `sortBy` | ترتيب حسب | `createdDate` | `?sortBy=name` |
| `sortDirection` | اتجاه الترتيب | `desc` | `?sortDirection=asc` |

### مثال استجابة مع الترقيم
```json
{
  "data": [...],
  "pagination": {
    "totalCount": 245,
    "pageNumber": 2,
    "pageSize": 20,
    "totalPages": 13,
    "hasPreviousPage": true,
    "hasNextPage": true,
    "firstPage": 1,
    "lastPage": 13
  }
}
```

---

## 🔍 Search & Filtering / البحث والتصفية

### معايير البحث المدعومة

| Controller | Searchable Fields | Filter Options |
|------------|------------------|----------------|
| **Users** | `userName`, `email`, `firstName`, `lastName` | `isActive`, `companyId`, `roleId` |
| **Companies** | `name`, `companyCode`, `description` | `isActive`, `industryType`, `city` |
| **Roles** | `name`, `description` | None |
| **Notifications** | `message` | `isRead`, `type`, `priority` |

### مثال بحث متقدم
```http
GET /api/users?search=أحمد&isActive=true&companyId=uuid&page=1&pageSize=10&sortBy=createdDate&sortDirection=desc
Authorization: Bearer {token}
```

---

## 🛠️ Rate Limiting / تحديد معدل الطلبات

### حدود الطلبات

| Endpoint Category | Limit | Time Window |
|------------------|-------|-------------|
| **Authentication** | 5 requests | per minute |
| **General API** | 100 requests | per minute |
| **File Upload** | 10 requests | per minute |
| **Reports** | 20 requests | per hour |

### استجابة تجاوز الحد
```json
{
  "error": {
    "code": "RATE_LIMIT_EXCEEDED",
    "message": "تجاوزت الحد المسموح من الطلبات",
    "retryAfter": 60
  }
}
```

---

## 📚 Additional Resources / موارد إضافية

### 🔗 روابط مفيدة

- **Swagger UI**: `https://api.karam.com/swagger`
- **API Status**: `https://status.karam.com`
- **Developer Portal**: `https://developers.karam.com`
- **Support**: `support@karam.com`

### 📱 SDKs و Libraries

- **JavaScript/TypeScript**: `npm install @karam/api-client`
- **C# .NET**: `NuGet: Karam.ApiClient`
- **Python**: `pip install karam-api-client`
- **PHP**: `composer require karam/api-client`

---

*📅 آخر تحديث: يناير 2024*
*📖 الإصدار: v1.0*
