import 'package:equatable/equatable.dart';

import '../../../core/constants/app_assets.dart';

class OnboardingItem extends Equatable {
  const OnboardingItem({
    required this.title,
    required this.description,
    this.image,
  });

  final String title;
  final String description;

  /// Illustration asset; null while the design still has an empty placeholder.
  final String? image;

  @override
  List<Object?> get props => [title, description, image];
}

const onboardingItems = [
  OnboardingItem(
    title: 'Танд тохирох ажлыг хиймэл оюун ухаанаар',
    description: 'Таны ур чадвар, туршлагад хамгийн сайн тохирох ажлыг ухаалгаар санал болгоно.',
    image: AppAssets.onboard1,
  ),
  OnboardingItem(
    title: 'Мэргэжлийн CV-г хялбархан бүтээ',
    description:
        'Бэлэн загвар болон хиймэл оюуны зөвлөгөөгөөр онцгой CV бэлтгээрэй.',
    image: AppAssets.onboard1,
  ),
  OnboardingItem(
    title: 'Ярилцлагадаа итгэлтэй бэлд',
    description: 'Тухайн ажлын онцлогт тохирсон асуулт, зөвлөгөөг хиймэл оюунаас аваарай.',
    image: AppAssets.onboard1,
  ),
];
