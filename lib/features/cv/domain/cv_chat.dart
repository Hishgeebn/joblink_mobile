import 'package:equatable/equatable.dart';

import 'cv_data.dart';

/// The chat's questions, in order. "1/7" in the header counts these.
enum CvStep {
  name,
  contact,
  career,
  hasExperience,
  experience,
  education,
  skills;

  String get question => switch (this) {
    name =>
      'Сайн байна уу! 👋 Би таны мэргэжлийн CV-г бүтээхэд тусална.\n'
          'Эхлээд тантай танилцъя. Таны овог, нэр хэн бэ?',
    contact => 'Баярлалаа! Холбоо барих мэдээллээ оруулна уу.',
    career =>
      'Одоо таны карьерын зорилгыг тодруулъя.\n'
          'Та ямар чиглэлээр ажиллахыг хүсэж байна вэ?',
    hasExperience => 'Өмнө нь ажиллаж байсан туршлагатай юу?',
    experience => 'Сүүлд ажилласан байгууллага, албан тушаалаа бичнэ үү.',
    education => 'Таны боловсролын мэдээллийг авъя. Ямар сургууль төгссөн бэ?',
    skills => 'Таны ур чадваруудыг бичнэ үү. Таслалаар тусгаарлаарай.',
  };

  /// Answered by typing in the input bar rather than a card.
  bool get typed => this == name || this == skills;

  /// The questions whose answers [data] still lacks.
  static List<CvStep> missingFrom(CvData data) => [
    if (data.firstName.isEmpty) name,
    if (data.phone.isEmpty || data.location.isEmpty) contact,
    if (data.headline.isEmpty) career,
    if (data.experience.isEmpty) ...[hasExperience, experience],
    if (data.education.isEmpty) education,
    if (data.skills.isEmpty) skills,
  ];
}

enum ChatAuthor { assistant, user }

class ChatMessage extends Equatable {
  const ChatMessage(this.author, this.text);

  final ChatAuthor author;
  final String text;

  @override
  List<Object?> get props => [author, text];
}
