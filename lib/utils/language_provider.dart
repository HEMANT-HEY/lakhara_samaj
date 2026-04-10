import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppLanguage { english, hindi }

class LanguageProvider extends ChangeNotifier {
  static final LanguageProvider _instance = LanguageProvider._internal();
  factory LanguageProvider() => _instance;
  LanguageProvider._internal();

  AppLanguage _language = AppLanguage.english;
  AppLanguage get language => _language;
  bool get isHindi => _language == AppLanguage.hindi;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final lang = prefs.getString('app_language') ?? 'english';
    _language = lang == 'hindi' ? AppLanguage.hindi : AppLanguage.english;
    notifyListeners();
  }

  Future<void> toggle() async {
    _language = _language == AppLanguage.english ? AppLanguage.hindi : AppLanguage.english;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_language', _language == AppLanguage.hindi ? 'hindi' : 'english');
    notifyListeners();
  }

  String get(String key) => _strings[key]?[_language] ?? key;
}

final Map<String, Map<AppLanguage, String>> _strings = {
  // ── General ─────────────────────────────────────────
  'app_name': {AppLanguage.english: 'Lakhara Samaj', AppLanguage.hindi: 'लखारा समाज'},
  'login': {AppLanguage.english: 'Login', AppLanguage.hindi: 'लॉगिन'},
  'register': {AppLanguage.english: 'Register', AppLanguage.hindi: 'रजिस्टर'},
  'submit': {AppLanguage.english: 'Submit', AppLanguage.hindi: 'सबमिट'},
  'save': {AppLanguage.english: 'Save Changes', AppLanguage.hindi: 'बदलाव सेव करें'},
  'logout': {AppLanguage.english: 'Logout', AppLanguage.hindi: 'लॉगआउट'},
  'cancel': {AppLanguage.english: 'Cancel', AppLanguage.hindi: 'रद्द'},
  'next': {AppLanguage.english: 'Next Step', AppLanguage.hindi: 'अगला कदम'},
  'previous': {AppLanguage.english: 'Previous', AppLanguage.hindi: 'पिछला'},

  // ── Greeting ────────────────────────────────────────
  'good_morning': {AppLanguage.english: 'Good Morning', AppLanguage.hindi: 'सुप्रभात'},
  'good_afternoon': {AppLanguage.english: 'Good Afternoon', AppLanguage.hindi: 'नमस्कार'},
  'good_evening': {AppLanguage.english: 'Good Evening', AppLanguage.hindi: 'शुभ संध्या'},

  // ── Login Screen ────────────────────────────────────
  'welcome_back': {AppLanguage.english: 'Welcome Back!', AppLanguage.hindi: 'वापस स्वागत है!'},
  'login_subtitle': {AppLanguage.english: 'Login with your mobile number & PIN', AppLanguage.hindi: 'मोबाइल नंबर और PIN से लॉगिन करें'},
  'mobile_number': {AppLanguage.english: 'Mobile Number', AppLanguage.hindi: 'मोबाइल नंबर'},
  'pin_label': {AppLanguage.english: '4-Digit PIN', AppLanguage.hindi: '4-अंकों का PIN'},
  'no_account': {AppLanguage.english: "Don't have an account? ", AppLanguage.hindi: 'खाता नहीं है? '},
  'register_here': {AppLanguage.english: 'Register Here', AppLanguage.hindi: 'यहाँ रजिस्टर करें'},
  'invalid_login': {AppLanguage.english: 'Invalid mobile number or PIN. Please try again.', AppLanguage.hindi: 'गलत मोबाइल नंबर या PIN। कृपया पुनः प्रयास करें।'},

  // ── Registration ────────────────────────────────────
  'new_registration': {AppLanguage.english: 'New Registration', AppLanguage.hindi: 'नया रजिस्ट्रेशन'},
  'personal_info': {AppLanguage.english: 'Personal Information', AppLanguage.hindi: 'व्यक्तिगत जानकारी'},
  'tell_about': {AppLanguage.english: 'Tell us about yourself', AppLanguage.hindi: 'अपने बारे में बताएं'},
  'address_details': {AppLanguage.english: 'Address Details', AppLanguage.hindi: 'पता विवरण'},
  'where_find': {AppLanguage.english: 'Where can we find you?', AppLanguage.hindi: 'आपका पता क्या है?'},
  'your_info': {AppLanguage.english: 'Your Information', AppLanguage.hindi: 'आपकी जानकारी'},
  'professional_family': {AppLanguage.english: 'Professional & family details', AppLanguage.hindi: 'पेशेवर और पारिवारिक विवरण'},
  'parent_details': {AppLanguage.english: "Parent's Details", AppLanguage.hindi: 'माता-पिता की जानकारी'},
  'parent_subtitle': {AppLanguage.english: 'Information about your parents', AppLanguage.hindi: 'आपके माता-पिता के बारे में'},
  'children_details': {AppLanguage.english: "Children's Details", AppLanguage.hindi: 'बच्चों की जानकारी'},
  'children_subtitle': {AppLanguage.english: 'Add information for each child', AppLanguage.hindi: 'प्रत्येक बच्चे की जानकारी दें'},
  'submit_register': {AppLanguage.english: 'Submit & Register', AppLanguage.hindi: 'सबमिट और रजिस्टर'},
  'reg_success': {AppLanguage.english: '✅ Registration successful! Please login with your mobile & PIN.', AppLanguage.hindi: '✅ रजिस्ट्रेशन सफल! कृपया मोबाइल और PIN से लॉगिन करें।'},
  'already_registered': {AppLanguage.english: 'This number is already registered. Please login.', AppLanguage.hindi: 'यह नंबर पहले से रजिस्टर है। कृपया लॉगिन करें।'},

  // ── Fields ──────────────────────────────────────────
  'full_name': {AppLanguage.english: 'Full Name', AppLanguage.hindi: 'पूरा नाम'},
  'father_name': {AppLanguage.english: "Father's Name", AppLanguage.hindi: 'पिता का नाम'},
  'gotra': {AppLanguage.english: 'Gotra', AppLanguage.hindi: 'गोत्र'},
  'caste': {AppLanguage.english: 'Caste', AppLanguage.hindi: 'जाति'},
  'temp_address': {AppLanguage.english: 'Temporary Address', AppLanguage.hindi: 'अस्थायी पता'},
  'perm_address': {AppLanguage.english: 'Permanent Address', AppLanguage.hindi: 'स्थायी पता'},
  'qualification': {AppLanguage.english: 'Qualification', AppLanguage.hindi: 'शिक्षा'},
  'occupation': {AppLanguage.english: 'Occupation / Work', AppLanguage.hindi: 'व्यवसाय / कार्य'},
  'spouse_name': {AppLanguage.english: 'Spouse Name', AppLanguage.hindi: 'पत्नी/पति का नाम'},
  'maternal_house': {AppLanguage.english: 'Maternal House (Mayka)', AppLanguage.hindi: 'मायका'},
  'mother_name': {AppLanguage.english: "Mother's Name", AppLanguage.hindi: 'माता का नाम'},
  'mother_maternal': {AppLanguage.english: "Mother's Maternal House", AppLanguage.hindi: 'माता का मायका'},
  'parent_qual': {AppLanguage.english: "Parent's Qualification", AppLanguage.hindi: 'माता-पिता की शिक्षा'},
  'parent_work': {AppLanguage.english: "Parent's Occupation", AppLanguage.hindi: 'माता-पिता का व्यवसाय'},
  'create_pin': {AppLanguage.english: 'Create 4-Digit PIN', AppLanguage.hindi: '4 अंकों का PIN बनाएं'},
  'confirm_pin': {AppLanguage.english: 'Confirm PIN', AppLanguage.hindi: 'PIN पुष्टि करें'},
  'child_name': {AppLanguage.english: "Child's Name", AppLanguage.hindi: 'बच्चे का नाम'},
  'add_child': {AppLanguage.english: 'Add Child', AppLanguage.hindi: 'बच्चा जोड़ें'},
  'no_children': {AppLanguage.english: 'No children added yet', AppLanguage.hindi: 'कोई बच्चा नहीं जोड़ा'},
  'add_child_hint': {AppLanguage.english: 'Tap "Add Child" to add details (optional)', AppLanguage.hindi: '"बच्चा जोड़ें" पर टैप करें (वैकल्पिक)'},

  // ── Home Screen ─────────────────────────────────────
  'community_members': {AppLanguage.english: 'Community Members', AppLanguage.hindi: 'समाज के सदस्य'},
  'see_all': {AppLanguage.english: 'See All', AppLanguage.hindi: 'सभी देखें'},
  'community_features': {AppLanguage.english: 'Community Features', AppLanguage.hindi: 'समाज सुविधाएँ'},
  'members': {AppLanguage.english: 'Members', AppLanguage.hindi: 'सदस्य'},
  'families': {AppLanguage.english: 'Families', AppLanguage.hindi: 'परिवार'},
  'events': {AppLanguage.english: 'Events', AppLanguage.hindi: 'कार्यक्रम'},
  'cities': {AppLanguage.english: 'Cities', AppLanguage.hindi: 'शहर'},
  'home': {AppLanguage.english: 'Home', AppLanguage.hindi: 'होम'},
  'profile': {AppLanguage.english: 'Profile', AppLanguage.hindi: 'प्रोफ़ाइल'},
  'members_directory': {AppLanguage.english: 'Members\nDirectory', AppLanguage.hindi: 'सदस्य\nसूची'},
  'events_functions': {AppLanguage.english: 'Events &\nFunctions', AppLanguage.hindi: 'कार्यक्रम'},
  'community_news': {AppLanguage.english: 'Community\nNews', AppLanguage.hindi: 'समाज\nसमाचार'},
  'gallery': {AppLanguage.english: 'Gallery', AppLanguage.hindi: 'गैलरी'},
  'no_members': {AppLanguage.english: 'No members registered yet', AppLanguage.hindi: 'अभी कोई सदस्य नहीं'},
  'coming_soon': {AppLanguage.english: 'Coming Soon', AppLanguage.hindi: 'जल्द आ रहा है'},

  // ── Profile / Edit ──────────────────────────────────
  'edit_profile': {AppLanguage.english: 'Edit Profile', AppLanguage.hindi: 'प्रोफ़ाइल संपादित करें'},
  'profile_updated': {AppLanguage.english: '✅ Profile updated successfully!', AppLanguage.hindi: '✅ प्रोफ़ाइल सफलतापूर्वक अपडेट!'},

  // ── Members ─────────────────────────────────────────
  'all_members': {AppLanguage.english: 'All Members', AppLanguage.hindi: 'सभी सदस्य'},
  'member_details': {AppLanguage.english: 'Member Details', AppLanguage.hindi: 'सदस्य विवरण'},
  'search_hint': {AppLanguage.english: 'Search by name, gotra, address...', AppLanguage.hindi: 'नाम, गोत्र, पता से खोजें...'},
  'no_results': {AppLanguage.english: 'No members found', AppLanguage.hindi: 'कोई सदस्य नहीं मिला'},
  'contact_personal': {AppLanguage.english: 'Contact & Personal', AppLanguage.hindi: 'संपर्क और व्यक्तिगत'},
  'professional_details': {AppLanguage.english: 'Professional Details', AppLanguage.hindi: 'व्यावसायिक विवरण'},
  'address': {AppLanguage.english: 'Address', AppLanguage.hindi: 'पता'},

  // ── Steps ───────────────────────────────────────────
  'step_personal': {AppLanguage.english: 'Personal', AppLanguage.hindi: 'व्यक्तिगत'},
  'step_address': {AppLanguage.english: 'Address', AppLanguage.hindi: 'पता'},
  'step_details': {AppLanguage.english: 'Details', AppLanguage.hindi: 'विवरण'},
  'step_parents': {AppLanguage.english: 'Parents', AppLanguage.hindi: 'माता-पिता'},
  'step_children': {AppLanguage.english: 'Children', AppLanguage.hindi: 'बच्चे'},
};
