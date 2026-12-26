import 'dart:io';

/// A file kept from one evening to the next, null in the tests: they do not
/// write on the disk.
///
/// Android empties the temporary folder of Flutter at each update of the app,
/// so the file goes beside it, in the folder Android keeps.
File? savedFile(String name) {
  if (Platform.environment.containsKey('FLUTTER_TEST')) return null;
  final folder = Directory('${Directory.systemTemp.parent.path}/files');
  return File('${folder.path}/$name');
}
