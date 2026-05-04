import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_theme.dart';
import '../../core/models/diagnosis_response.dart';
import 'consult_screen.dart';

class ResultsScreen extends StatefulWidget {
  final DiagnosisResponse? diagnosisResult;
  
  const ResultsScreen({Key? key, this.diagnosisResult}) : super(key: key);

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  bool _isSaving = false;
  bool _isArabic = true;

  String _translate(String text) {
    if (!_isArabic) return text;
    // UI Translations
    switch (text) {
      case 'AI Analysis Result': return 'نتيجة الفحص بالذكاء الاصطناعي';
      case 'Results': return 'النتائج';
      case 'No diagnosis result available.': return 'لا توجد نتيجة تشخيص متاحة.';
      case 'Diagnosis': return 'التشخيص';
      case 'AI Confidence Score': return 'دقة الذكاء الاصطناعي';
      case 'Detailed Analysis': return 'التحليل المفصل';
      case 'Description': return 'الوصف';
      case 'Treatment': return 'العلاج';
      case 'Medication': return 'الأدوية';
      case 'Advice': return 'النصيحة';
      case 'Save': return 'حفظ';
      case 'Saving...': return 'جاري الحفظ...';
      case 'Book Consult': return 'حجز استشارة';
      case 'Please log in to save history': return 'يرجى تسجيل الدخول لحفظ السجل';
      case 'Diagnosis saved to history!': return 'تم حفظ التشخيص في السجل!';
      case 'Failed to save to history': return 'فشل في حفظ التشخيص';
      
      // Disease Translations
      case 'Calculus': return 'جير الأسنان (Calculus)';
      case 'Caries': return 'تسوس الأسنان (Caries)';
      case 'Gingivitis': return 'التهاب اللثة (Gingivitis)';
      case 'Hypodontia': return 'نقص الأسنان (Hypodontia)';
      case 'Ulcers': return 'تقرحات الفم (Ulcers)';
      
      // Calculus Details
      case 'Hardened plaque (tartar) that forms on teeth due to mineral deposits.': 
        return 'طبقة البلاك المتصلبة (الجير) التي تتكون على الأسنان بسبب الترسبات المعدنية.';
      case 'Requires professional dental cleaning (scaling) by a dentist.':
        return 'يتطلب تنظيف أسنان احترافي (إزالة الجير) من قبل طبيب الأسنان.';
      case 'Brush twice daily, use floss, and schedule regular dental checkups.':
        return 'اغسل أسنانك مرتين يومياً، استخدم خيط الأسنان، وحدد مواعيد منتظمة لفحص الأسنان.';
      case 'Antiseptic mouthwash to reduce bacterial accumulation.':
        return 'غسول فم مطهر لتقليل تراكم البكتيريا.';
        
      // Caries Details
      case 'Tooth decay caused by bacterial activity breaking down tooth enamel.':
        return 'تسوس الأسنان الناتج عن نشاط البكتيريا الذي يكسر مينا الأسنان.';
      case 'Professional treatment, such as fillings, crowns, or root canals.':
        return 'علاج احترافي مثل الحشوات، التيجان، أو علاج الجذور.';
      case 'Reduce sugar intake and use fluoride-enriched toothpaste.':
        return 'قلل من تناول السكريات واستخدم معجون أسنان غني بالفلورايد.';
      case 'Fluoride varnish or professional-grade desensitizing agents.':
        return 'فلورايد موضعي أو عوامل إزالة الحساسية الاحترافية.';
        
      // Gingivitis Details
      case 'A mild form of gum disease causing inflammation, redness, and swelling.':
        return 'شكل خفيف من أمراض اللثة يسبب التهاباً، احمراراً، وتورماً.';
      case 'Professional cleaning and improved oral hygiene routine.':
        return 'تنظيف احترافي وتحسين روتين العناية بنظافة الفم.';
      case 'Use a soft-bristled toothbrush and clean between teeth daily.':
        return 'استخدم فرشاة أسنان ذات شعيرات ناعمة ونظف بين أسنانك يومياً.';
      case 'Antibacterial mouth rinse (e.g., Chlorhexidine) as prescribed.':
        return 'غسول فم مضاد للبكتيريا (مثل كلورهيكسيدين) حسب الوصفة الطبية.';
        
      // Hypodontia Details
      case 'A developmental condition characterized by the congenital absence of one or more teeth.':
        return 'حالة نمو تتميز بالغياب الخلقي لسن أو أكثر.';
      case 'Orthodontic assessment, dental implants, or bridges.':
        return 'تقييم تقويم الأسنان، زراعة الأسنان، أو التركيبات (الجسور).';
      case 'Consult a pediatric dentist or orthodontist early for a treatment plan.':
        return 'استشر طبيب أسنان أطفال أو أخصائي تقويم مبكراً لوضع خطة علاج.';
      case 'Not applicable (Requires structural intervention, not medication).':
        return 'غير قابل للتطبيق (يتطلب تدخلاً هيكلياً، وليس أدوية).';
        
      // Ulcers Details
      case 'Small, painful lesions (canker sores) that develop in the mouth or at the base of gums.':
        return 'تقرحات صغيرة ومؤلمة تظهر في الفم أو عند قاعدة اللثة.';
      case 'Usually heal on their own; topical treatments can speed healing.':
        return 'عادةً ما تلتئم من تلقاء نفسها؛ العلاجات الموضعية يمكن أن تسرع الشفاء.';
      case 'Avoid spicy, acidic, or rough-textured foods while healing.':
        return 'تجنب الأطعمة الحارة، الحمضية، أو القاسية أثناء الشفاء.';
      case 'Over-the-counter topical analgesic gels or anti-inflammatory mouth rinses.':
        return 'جل مسكن موضعي أو غسول فم مضاد للالتهابات.';
        
      // Fallback details
      case 'No detailed info available.': return 'لا توجد معلومات مفصلة متاحة.';
      case 'Please consult a dentist.': return 'يرجى استشارة طبيب أسنان.';
      case 'Maintain good oral hygiene.': return 'حافظ على نظافة الفم الجيدة.';
      case 'Consult a professional.': return 'استشر متخصصاً.';
        
      default: return text;
    }
  }

  Future<void> _saveToHistory() async {
    if (widget.diagnosisResult == null) return;
    
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_translate('Please log in to save history'))),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('history')
          .add({
        'date': FieldValue.serverTimestamp(),
        'condition': widget.diagnosisResult!.prediction,
        'confidence': widget.diagnosisResult!.confidence,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_translate('Diagnosis saved to history!'))),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_translate('Failed to save to history'))),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.diagnosisResult;
    
    // If somehow null, show fallback
    if (result == null) {
      return Scaffold(
        appBar: AppBar(title: Text(_translate('Results'))),
        body: Center(child: Text(_translate('No diagnosis result available.'))),
      );
    }

    final confidencePercent = (result.confidence * 100).toStringAsFixed(1);
    
    return Directionality(
      textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: Colors.grey.shade50,
        appBar: AppBar(
          title: Text(
            _translate('AI Analysis Result'),
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          actions: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: IconButton(
                icon: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryTeal.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.primaryTeal.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.language, size: 16, color: AppTheme.primaryTeal),
                      const SizedBox(width: 4),
                      Text(
                        _isArabic ? 'EN' : 'عربي',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryTeal,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                onPressed: () {
                  setState(() {
                    _isArabic = !_isArabic;
                  });
                },
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Score Card
                _buildScoreCard(_translate(result.prediction), confidencePercent)
                    .animate().fadeIn(duration: 500.ms).slideY(begin: 0.1),
                
                const SizedBox(height: 24),
                
                // Details Sections
                Text(
                  _translate('Detailed Analysis'),
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkTeal,
                  ),
                ).animate().fadeIn(delay: 200.ms),
                
                const SizedBox(height: 16),
                
                _buildInfoSection(
                  title: _translate('Description'),
                  content: _translate(result.details.description),
                  icon: Icons.info_outline,
                  color: Colors.blueAccent,
                ).animate().fadeIn(delay: 300.ms).slideX(begin: 0.1),
                
                const SizedBox(height: 16),
                
                _buildInfoSection(
                  title: _translate('Treatment'),
                  content: _translate(result.details.treatment),
                  icon: Icons.medical_services_outlined,
                  color: AppTheme.primaryTeal,
                ).animate().fadeIn(delay: 400.ms).slideX(begin: 0.1),
                
                const SizedBox(height: 16),
                
                _buildInfoSection(
                  title: _translate('Medication'),
                  content: _translate(result.details.medication),
                  icon: Icons.medication_liquid_outlined,
                  color: Colors.orangeAccent,
                ).animate().fadeIn(delay: 500.ms).slideX(begin: 0.1),
                
                const SizedBox(height: 16),
                
                _buildInfoSection(
                  title: _translate('Advice'),
                  content: _translate(result.details.advice),
                  icon: Icons.lightbulb_outline,
                  color: Colors.amber,
                ).animate().fadeIn(delay: 600.ms).slideX(begin: 0.1),
                
                const SizedBox(height: 40),
                
                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _isSaving ? null : _saveToHistory,
                        icon: _isSaving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            : const Icon(Icons.bookmark_border),
                        label: Text(
                          _isSaving ? _translate('Saving...') : _translate('Save'),
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.mintGreen,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 2,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const ConsultScreen()),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryTeal,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 5,
                          shadowColor: AppTheme.primaryTeal.withOpacity(0.5),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _translate('Book Consult'),
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(_isArabic ? Icons.arrow_back_rounded : Icons.arrow_forward_rounded, size: 20),
                          ],
                        ),
                      ),
                    ),
                  ],
                ).animate().fadeIn(delay: 700.ms).slideY(begin: 0.2),
                
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

  Widget _buildScoreCard(String prediction, String confidence) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primaryTeal, AppTheme.darkTeal],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryTeal.withOpacity(0.4),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _translate('Diagnosis'),
                style: GoogleFonts.poppins(
                  color: Colors.white70,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.analytics, color: Colors.white, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      '$confidence%',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            prediction,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _translate('AI Confidence Score'),
            style: GoogleFonts.poppins(
              color: Colors.white60,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection({
    required String title,
    required String content,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
        border: Border.all(color: Colors.grey.shade100, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 16),
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.only(top: 16, bottom: 12),
            child: Divider(height: 1, thickness: 1),
          ),
          Text(
            content,
            style: GoogleFonts.poppins(
              fontSize: 15,
              height: 1.6,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }
}
