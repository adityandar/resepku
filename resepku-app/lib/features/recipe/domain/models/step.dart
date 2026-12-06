// {
//           "id": "3fa85f64-5717-4562-b3fc-2c963f66afa6",
//           "step_number": 1,
//           "instruction": "Tumis bawang putih hingga harum selama 2 menit.",
//           "timer_seconds": 120
//         }
import 'package:resepku_app/dependencies/dependencies.dart';

part 'step.freezed.dart';

@freezed
class Step({
  required final String id,
  required final int stepNumber,
  required final String instruction,
  required final Duration timer,
}) with _$Step;
