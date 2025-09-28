import 'package:flutter/material.dart';
import 'package:salla/constants/app_constants.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          'سياسة الخصوصية',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: AppTypography.semiBold,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Last Updated
              Text(
                'آخر تحديث: ${DateTime.now().toString().split(' ')[0]}',
                style: TextStyle(
                  fontSize: AppTypography.fontSizeSM,
                  color: AppColors.textSecondary,
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              // Introduction
              _buildSection(
                'مقدمة',
                'نحن في تطبيق سلا نحترم خصوصيتك ونلتزم بحماية بياناتك الشخصية. توضح هذه السياسة كيفية جمع واستخدام وحماية معلوماتك.',
              ),

              // Information We Collect
              _buildSection(
                'المعلومات التي نجمعها',
                'نجمع المعلومات التي تقدمها لنا مباشرة مثل الاسم، البريد الإلكتروني، رقم الهاتف، وعنوان الشحن. كما نجمع معلومات الاستخدام مثل تفضيلات التسوق وسجل الطلبات.',
              ),

              // How We Use Information
              _buildSection(
                'كيف نستخدم معلوماتك',
                'نستخدم معلوماتك ل:\n• معالجة وتوصيل طلباتك\n• تحسين خدماتنا وتجربة المستخدم\n• إرسال تحديثات حول الطلبات والعروض\n• ضمان أمان حسابك',
              ),

              // Information Sharing
              _buildSection(
                'مشاركة المعلومات',
                'لا نبيع أو نؤجر معلوماتك الشخصية لأطراف ثالثة. نشارك المعلومات فقط عند الضرورة مع:\n• شركاء الشحن لتوصيل الطلبات\n• مزودي خدمات الدفع لمعالجة المعاملات\n• الجهات الحكومية عند طلبها قانونياً',
              ),

              // Data Security
              _buildSection(
                'أمان البيانات',
                'نتخذ تدابير أمنية متقدمة لحماية بياناتك:\n• تشفير البيانات أثناء النقل والتخزين\n• الوصول المحدود للبيانات\n• النسخ الاحتياطي المنتظم\n• المراقبة المستمرة للأمان',
              ),

              // Cookies and Tracking
              _buildSection(
                'ملفات تعريف الارتباط والتتبع',
                'نستخدم ملفات تعريف الارتباط لتحسين تجربتك في التطبيق. يمكنك إدارة إعدادات ملفات تعريف الارتباط من إعدادات جهازك.',
              ),

              // Your Rights
              _buildSection(
                'حقوقك',
                'لديك الحق في:\n• الوصول إلى بياناتك الشخصية\n• تصحيح المعلومات غير الدقيقة\n• حذف حسابك وبياناتك\n• الاعتراض على معالجة بياناتك\n• نقل بياناتك إلى خدمة أخرى',
              ),

              // Data Retention
              _buildSection(
                'مدة الاحتفاظ بالبيانات',
                'نحتفظ ببياناتك الشخصية للمدة اللازمة لتقديم الخدمات. بعد إغلاق الحساب، نحتفظ بالبيانات الأساسية لأغراض قانونية ولمدة لا تتجاوز 3 سنوات.',
              ),

              // Children's Privacy
              _buildSection(
                'خصوصية الأطفال',
                'خدماتنا غير موجهة للأطفال دون 13 عاماً. لا نجمع عمداً معلومات شخصية من الأطفال دون موافقة الوالدين.',
              ),

              // Changes to Privacy Policy
              _buildSection(
                'تعديل سياسة الخصوصية',
                'قد نحدث هذه السياسة من وقت لآخر. سيتم إشعارك بالتغييرات المهمة عبر التطبيق أو البريد الإلكتروني.',
              ),

              // Contact Us
              _buildSection(
                'تواصل معنا',
                'إذا كان لديك أسئلة حول خصوصيتك أو بياناتك، يمكنك التواصل معنا:\n\nالبريد الإلكتروني: privacy@salla.com\nالهاتف: +20 123 456 7890',
              ),

              const SizedBox(height: AppSpacing.xl),

              // Accept Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('موافقة'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: AppTypography.fontSizeLG,
            fontWeight: AppTypography.semiBold,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          content,
          style: TextStyle(
            fontSize: AppTypography.fontSizeMD,
            color: AppColors.textPrimary,
            height: 1.5,
          ),
          textAlign: TextAlign.justify,
        ),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }
}
