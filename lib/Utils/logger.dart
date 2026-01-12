import 'package:logger/logger.dart';

Logger logger(Type type) =>
    Logger(printer: CustomPrinter(type.toString()), level: Level.debug);

class CustomPrinter extends LogPrinter {
  final String className;
  final PrettyPrinter _prettyPrinter = PrettyPrinter();

  CustomPrinter(this.className);

  @override
  List<String> log(LogEvent event) {
    final color = _prettyPrinter.levelColors?[event.level];
    final emoji = _prettyPrinter.levelEmojis?[event.level];
    final message = event.message;

    return [color!('$emoji $className: $message')];
  }
}
