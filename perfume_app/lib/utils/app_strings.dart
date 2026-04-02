class AppStrings {
  final bool isAr;
  const AppStrings({required this.isAr});

  // ── App ───────────────────────────────────────────────────
  String get appName => isAr ? 'معطرات' : 'Fragrance Studio';
  String get tagline => isAr ? 'اختر عطرك المثالي' : 'Craft Your Signature Scent';

  // ── Nav / Common ──────────────────────────────────────────
  String get collection => isAr ? 'المجموعة' : 'Collection';
  String get brands => isAr ? 'الماركات' : 'Brands';
  String get all => isAr ? 'الكل' : 'All';
  String get search => isAr ? 'ابحث عن عطر...' : 'Search fragrance...';
  String get save => isAr ? 'حفظ' : 'Save';
  String get cancel => isAr ? 'إلغاء' : 'Cancel';
  String get delete => isAr ? 'حذف' : 'Delete';
  String get edit => isAr ? 'تعديل' : 'Edit';
  String get add => isAr ? 'إضافة' : 'Add';
  String get confirm => isAr ? 'تأكيد' : 'Confirm';
  String get yes => isAr ? 'نعم' : 'Yes';
  String get no => isAr ? 'لا' : 'No';
  String get back => isAr ? 'رجوع' : 'Back';
  String get noItems => isAr ? 'لا توجد عناصر' : 'No items found';
  String get loading => isAr ? 'جارٍ التحميل...' : 'Loading...';
  String get addPhoto => isAr ? 'إضافة صورة' : 'Add Photo';
  String get changePhoto => isAr ? 'تغيير الصورة' : 'Change Photo';

  // ── Home ──────────────────────────────────────────────────
  String get filterByBrand => isAr ? 'تصفية حسب الماركة' : 'Filter by Brand';
  String get availableSamples => isAr ? 'العينات المتاحة' : 'Available Samples';
  String get requestSample => isAr ? 'طلب عينة' : 'Request Sample';
  String get available => isAr ? 'متاح' : 'Available';
  String get unavailable => isAr ? 'غير متاح' : 'Unavailable';

  // ── Perfume Detail ────────────────────────────────────────
  String get inspiredBy => isAr ? 'مستوحى من' : 'Inspired By';
  String get scentNotes => isAr ? 'مكونات العطر' : 'Scent Notes';
  String get description => isAr ? 'الوصف' : 'Description';
  String get brand => isAr ? 'الماركة' : 'Brand';

  // ── Sample Request Form ───────────────────────────────────
  String get sampleRequest => isAr ? 'طلب عينة' : 'Sample Request';
  String get concentration => isAr ? 'التركيز (%)' : 'Concentration (%)';
  String get concentrationHint => isAr ? 'مثال: 20 أو 25.5' : 'e.g. 20 or 25.5';
  String get concentrationInfo =>
      isAr ? 'أدخل نسبة التركيز المطلوبة' : 'Enter desired concentration percentage';
  String get customerName => isAr ? 'الاسم' : 'Your Name';
  String get customerNameHint => isAr ? 'أدخل اسمك' : 'Enter your name';
  String get phone => isAr ? 'رقم الهاتف' : 'Phone Number';
  String get phoneHint => isAr ? 'أدخل رقم هاتفك' : 'Enter your phone number';
  String get specialNotes => isAr ? 'ملاحظات خاصة' : 'Special Notes';
  String get specialNotesHint =>
      isAr ? 'أي تفاصيل إضافية...' : 'Any additional details...';
  String get submitRequest => isAr ? 'إرسال الطلب' : 'Submit Request';
  String get sendViaWhatsApp => isAr ? 'إرسال عبر واتساب' : 'Send via WhatsApp';
  String get requestSent => isAr ? 'تم إرسال الطلب!' : 'Request Sent!';
  String get requestSentDesc =>
      isAr ? 'سنتواصل معك قريباً' : 'We will contact you shortly';
  String get fieldRequired => isAr ? 'هذا الحقل مطلوب' : 'This field is required';
  String get invalidPhone => isAr ? 'رقم هاتف غير صالح' : 'Invalid phone number';
  String get invalidConcentration =>
      isAr ? 'أدخل نسبة صحيحة (0-100)' : 'Enter valid percentage (0-100)';

  // ── Admin ─────────────────────────────────────────────────
  String get adminPanel => isAr ? 'لوحة الإدارة' : 'Admin Panel';
  String get adminLogin => isAr ? 'تسجيل دخول المدير' : 'Admin Login';
  String get password => isAr ? 'كلمة المرور' : 'Password';
  String get passwordHint => isAr ? 'أدخل كلمة المرور' : 'Enter password';
  String get wrongPassword => isAr ? 'كلمة المرور غير صحيحة' : 'Incorrect password';
  String get login => isAr ? 'دخول' : 'Login';
  String get logout => isAr ? 'تسجيل الخروج' : 'Logout';
  String get managePerfumes => isAr ? 'إدارة العطور' : 'Manage Perfumes';
  String get manageBrands => isAr ? 'إدارة الماركات' : 'Manage Brands';
  String get addPerfume => isAr ? 'إضافة عطر' : 'Add Perfume';
  String get editPerfume => isAr ? 'تعديل العطر' : 'Edit Perfume';
  String get addBrand => isAr ? 'إضافة ماركة' : 'Add Brand';
  String get editBrand => isAr ? 'تعديل الماركة' : 'Edit Brand';
  String get perfumeName => isAr ? 'اسم العطر' : 'Perfume Name';
  String get perfumeNameAr => isAr ? 'اسم العطر (عربي)' : 'Perfume Name (Arabic)';
  String get brandName => isAr ? 'اسم الماركة' : 'Brand Name';
  String get brandNameAr => isAr ? 'اسم الماركة (عربي)' : 'Brand Name (Arabic)';
  String get descriptionEn => isAr ? 'الوصف (إنجليزي)' : 'Description (English)';
  String get descriptionAr => isAr ? 'الوصف (عربي)' : 'Description (Arabic)';
  String get inspiredByEn => isAr ? 'مستوحى من (إنجليزي)' : 'Inspired By (English)';
  String get inspiredByAr => isAr ? 'مستوحى من (عربي)' : 'Inspired By (Arabic)';
  String get scentNotesEn => isAr ? 'مكونات العطر (إنجليزي)' : 'Scent Notes (English)';
  String get scentNotesAr => isAr ? 'مكونات العطر (عربي)' : 'Scent Notes (Arabic)';
  String get selectBrand => isAr ? 'اختر الماركة' : 'Select Brand';
  String get markAvailable => isAr ? 'متاح للطلب' : 'Available for Order';
  String get deleteConfirm =>
      isAr ? 'هل أنت متأكد من الحذف؟' : 'Are you sure you want to delete?';
  String get totalPerfumes => isAr ? 'إجمالي العطور' : 'Total Perfumes';
  String get totalBrands => isAr ? 'إجمالي الماركات' : 'Total Brands';

  // ── Notes ──────────────────────────────────────────────────
  String get topNotes    => isAr ? 'نوتات الرأس'   : 'Top Notes';
  String get middleNotes => isAr ? 'نوتات القلب'   : 'Middle Notes';
  String get baseNotes   => isAr ? 'نوتات القاعدة' : 'Base Notes';
  String get category    => isAr ? 'الفئة'         : 'Category';
  String get categories  => isAr ? 'الفئات'        : 'Categories';
}
