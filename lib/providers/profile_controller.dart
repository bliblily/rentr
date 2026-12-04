import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rentr/core/core.dart';

import 'action_notifier.dart';
import 'auth_providers.dart';
import 'repository_providers.dart';
import 'service_providers.dart';

class ProfileController extends ActionNotifier {
  /// Saves the name and phone. A new photo is uploaded to Cloudinary first.
  /// Names already copied into old applications, tenancies and payments are not changed.
  Future<bool> save({required String name, required String phone, XFile? newPhoto}) =>
      run(() async {
        final user = ref.read(appUserProvider).valueOrNull;
        if (user == null) throw const AppException('Please sign in again.');

        String? photoUrl;
        if (newPhoto != null) {
          photoUrl = await ref
              .read(cloudinaryServiceProvider)
              .uploadImage(newPhoto, folder: CloudinaryFolders.avatar(user.uid));
        }
        await ref
            .read(userRepositoryProvider)
            .updateProfile(user.uid, name: name, phone: phone, photoUrl: photoUrl);
      });
}

final profileControllerProvider =
    AsyncNotifierProvider<ProfileController, void>(ProfileController.new);
