# تثبيت لوحة تحكم «غرباء» على cPanel

تتيح لوحة الإدارة تحرير تصنيفات الأذكار ونصوصها، وإضافة تلاوات برابط صوتي أو برفع ملف. يقرأ التطبيق المحتوى المنشور من واجهتين عامتين بصيغة JSON. يحتوي مجلد `admin/` على إضافات «غرباء» التي تُدمج في مشروع Laravel.

## 1. تجهيز الاستضافة

تستخدم الخطوات التالية Laravel 12 وFilament 3.3. تحتاج إلى PHP 8.2 أو أحدث متوافق مع Laravel 12، وComposer 2، وMySQL أو MariaDB. فعّل إضافات PHP المطلوبة، ومنها `pdo_mysql` و`intl` و`mbstring` و`fileinfo` و`openssl` و`xml` و`curl` و`zip`. تأكد من أن أمر `php -v` في Terminal يستخدم إصدار PHP الذي اخترته للموقع.

من cPanel أنشئ قاعدة بيانات ومستخدمًا لها، وامنحه صلاحيات على قاعدة المشروع. أنشئ نطاقًا فرعيًا مع HTTPS. تستخدم الأمثلة `admin.example.com` عنوانًا افتراضيًا.

## 2. إنشاء مشروع Laravel وتثبيت Filament

نفّذ الأوامر التالية من Terminal في مجلد حساب الاستضافة. عند طلب معرّف اللوحة اقبل القيمة `admin`.

```bash
cd ~
composer create-project laravel/laravel ghurba-admin "^12.0"
cd ghurba-admin
composer require "filament/filament:^3.3" -W
php artisan filament:install --panels
php artisan install:api
```

## 3. إضافة ملفات «غرباء»

داخل `~/ghurba-admin`، ادمج المجلدات التالية من هذا المستودع مع المجلدات التي أنشأها Laravel. استبدل ملف مسارات API الافتراضي في المشروع الجديد عند النسخ.

| المصدر داخل المستودع | الوجهة داخل مشروع Laravel |
| --- | --- |
| `admin/app/Models/` | `app/Models/` |
| `admin/app/Filament/Resources/` | `app/Filament/Resources/` |
| `admin/app/Http/Controllers/Api/` | `app/Http/Controllers/Api/` |
| `admin/database/migrations/` | `database/migrations/` |
| `admin/database/seeders/GhurbaSeeder.php` | `database/seeders/GhurbaSeeder.php` |
| `admin/routes/api.php` | `routes/api.php` |

## 4. إعداد البيئة وتحديد حساب المدير

عدّل القيم التالية في ملف `.env` على الخادم. استبدل قيم المثال ببيانات قاعدة الاستضافة وبريد المدير الذي ستستخدمه عند إنشاء حسابه. احتفظ بقيمة `APP_KEY` التي أنشأها Laravel.

```dotenv
APP_NAME="غرباء"
APP_ENV=production
APP_DEBUG=false
APP_URL=https://admin.example.com
APP_LOCALE=ar
GHURBA_ADMIN_EMAIL=admin@example.com

DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=your_database
DB_USERNAME=your_database_user
DB_PASSWORD="your_database_password"
```

يحدّد Filament صلاحية الدخول إلى لوحة الإنتاج من نموذج المستخدم. أنشئ `config/ghurba.php` لقراءة بريد المدير من إعدادات الخادم.

```php
<?php

return [
    'admin_email' => env('GHURBA_ADMIN_EMAIL'),
];
```

في `app/Models/User.php` أضف الاستيرادين التاليين إلى الاستيرادات الموجودة.

```php
use Filament\Models\Contracts\FilamentUser;
use Filament\Panel;
```

أضف `implements FilamentUser` إلى تعريف الصنف ليصبح `class User extends Authenticatable implements FilamentUser`. احتفظ بخصائص الصنف وطرقه الحالية، وأضف هذه الطريقة داخله.

```php
public function canAccessPanel(Panel $panel): bool
{
    $adminEmail = config('ghurba.admin_email');

    return $panel->getId() === 'admin'
        && is_string($adminEmail)
        && $adminEmail !== ''
        && $this->email === $adminEmail;
}
```

بهذا يمنح تسجيل الدخول صلاحية اللوحة للحساب المطابق تمامًا لبريد المدير. أنشئ هذا الحساب من Terminal، واترك التسجيل العام للزوار معطّلًا.

```bash
php artisan config:clear
php artisan migrate --seed --seeder=GhurbaSeeder
php artisan storage:link
php artisan make:filament-user
php artisan optimize
```

يضيف `GhurbaSeeder` ستة تصنيفات أولية. أدخل الأذكار والمقاطع الصوتية من اللوحة.

## 5. توجيه النطاق والتحقق

في **cPanel → Domains** اضبط **Document Root** للنطاق الفرعي على `ghurba-admin/public` داخل مجلد حسابك. إذا كانت الاستضافة تقيّد وجهة النطاق، اطلب من مزودها توجيهه إلى مجلد `public` داخل مشروع Laravel. يحتاج خادم الويب إلى صلاحية الكتابة في `storage/` و`bootstrap/cache/`.

افتح `https://admin.example.com/admin` وسجّل الدخول بحساب المدير. أضف ذكرًا ضمن تصنيف منشور وفعّل حالة النشر، ثم راجع الاستجابة تحت مفتاح `categories`. تعرض واجهة الصوتيات العناصر المنشورة ذات الرابط أو الملف تحت مفتاح `audio`.

```bash
php artisan route:list --path=api/v1
curl -fsS https://admin.example.com/api/v1/adhkar
curl -fsS https://admin.example.com/api/v1/audio
```

تحفظ اللوحة ملفات الصوت المرفوعة على قرص `public`. يتيح أمر `storage:link` الوصول إليها عبر روابط مباشرة، بما فيها الملفات التي أوقفت عرضها في قائمة الصوتيات. اضبط حدود الرفع في PHP وLivewire بما يلائم حجم الملفات التي ستنشرها.

## 6. ربط نسخة التطبيق باللوحة

في ملف `app/lib/src/services/remote_content.dart` من مشروع Flutter، ضع عنوان خادمك في `kAdminBaseUrl` من دون مسار `/api` أو شرطة مائلة في النهاية، ثم أعد بناء التطبيق.

```dart
const String kAdminBaseUrl = 'https://admin.example.com';
```

تحصل النسخة المربوطة على الأذكار والمقاطع المنشورة عند تحميل المحتوى. يمكنك التحقق من الربط بإضافة ذكر تجريبي ومراجعة قسم «الملاذ» في التطبيق.

للتوسع في إعداد صلاحيات الدخول وتوجيه طلبات API، راجع [دليل Filament 3](https://filamentphp.com/docs/3.x/panels/installation) و[دليل مسارات Laravel 12](https://laravel.com/docs/12.x/routing).
