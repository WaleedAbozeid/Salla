import 'package:flutter/material.dart';
import 'package:salla/constants/app_constants.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(
          'الشروط والأحكام',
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
                'مرحباً بك في تطبيق سلا. هذه الشروط والأحكام تحكم استخدامك لتطبيقنا وخدماتنا. باستخدام التطبيق، فإنك توافق على الالتزام بهذه الشروط.',
              ),

              // User Accounts
              _buildSection(
                'حسابات المستخدمين',
                'يجب عليك تقديم معلومات دقيقة وحديثة عند إنشاء حساب. أنت مسؤول عن الحفاظ على سرية كلمة المرور الخاصة بك.',
              ),

              // Use of Service
              _buildSection(
                'استخدام الخدمة',
                'يُسمح لك باستخدام التطبيق للأغراض الشخصية فقط. لا يُسمح بإعادة بيع أو توزيع منتجاتنا إلا بموافقة كتابية مسبقة.',
              ),

              // Orders and Payment
              _buildSection(
                'الطلبات والدفع',
                'جميع الطلبات تخضع للتوفر والقبول. نحتفظ بالحق في رفض أي طلب. الدفع يتم عبر طرق آمنة ومشفرة.',
              ),

              // Shipping and Delivery
              _buildSection(
                'الشحن والتوصيل',
                'نسعى لتوصيل الطلبات في أسرع وقت ممكن. أوقات التوصيل التقريبية تُحدد عند الطلب. نحن غير مسؤولين عن التأخيرات الناتجة عن ظروف خارجة عن سيطرتنا.',
              ),

              // Returns and Refunds
              _buildSection(
                'الإرجاع والاسترداد',
                'يمكن إرجاع المنتجات خلال 14 يوماً من استلامها بشرط أن تكون في حالتها الأصلية. سيتم استرداد المبلغ خلال 5-7 أيام عمل.',
              ),

              // Privacy Policy
              _buildSection(
                'سياسة الخصوصية',
                'نحن نحترم خصوصيتك. جميع البيانات الشخصية محمية وتُستخدم فقط لتحسين خدماتنا ولإتمام الطلبات. لا نشارك معلوماتك مع أطراف ثالثة إلا عند الضرورة.',
              ),

              // Intellectual Property
              _buildSection(
                'الملكية الفكرية',
                'جميع المحتويات في التطبيق محمية بحقوق الطبع والنشر. لا يُسمح بنسخ أو توزيع أي محتوى بدون إذن كتابي.',
              ),

              // Limitation of Liability
              _buildSection(
                'تحديد المسؤولية',
                'نحن نسعى لتقديم أفضل خدمة ممكنة، لكننا لا نتحمل مسؤولية أي أضرار غير مباشرة أو تبعية ناتجة عن استخدام التطبيق.',
              ),

              // Changes to Terms
              _buildSection(
                'تعديل الشروط',
                'نحتفظ بالحق في تعديل هذه الشروط في أي وقت. سيتم إشعار المستخدمين بالتغييرات المهمة عبر التطبيق أو البريد الإلكتروني.',
              ),

              // Contact Us
              _buildSection(
                'تواصل معنا',
                'إذا كان لديك أي أسئلة حول هذه الشروط، يمكنك التواصل معنا عبر:\n\nالبريد الإلكتروني: support@salla.com\nالهاتف: +20 123 456 7890',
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
