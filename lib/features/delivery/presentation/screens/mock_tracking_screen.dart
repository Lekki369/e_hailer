import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/failures/app_failure.dart';
import '../../domain/entities/tracking_result.dart';
import '../providers/tracking_providers.dart';

class MockTrackingScreen extends HookConsumerWidget {
  const MockTrackingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formKey = useMemoized(GlobalKey<FormState>.new);
    final controller = useTextEditingController();
    final submittedWaybill = useState<String?>(null);
    final waybill = submittedWaybill.value;
    final lookup =
        waybill == null ? null : ref.watch(trackingLookupProvider(waybill));

    void submit() {
      if (!formKey.currentState!.validate()) {
        submittedWaybill.value = null;
        return;
      }
      final number = TrackingResult.normalizeNumber(controller.text);
      if (number == waybill) {
        ref.invalidate(trackingLookupProvider(number));
      } else {
        submittedWaybill.value = number;
      }
    }

    final retry = waybill == null
        ? null
        : () => ref.invalidate(trackingLookupProvider(waybill));
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('e-Hailer')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Track a demo parcel',
                        style: textTheme.headlineMedium),
                    const SizedBox(height: 20),
                    Form(
                      key: formKey,
                      child: TextFormField(
                        controller: controller,
                        decoration: const InputDecoration(
                          labelText: 'Waybill number',
                          helperText: 'Try DEMO-1001 or DEMO-1002.',
                          border: OutlineInputBorder(),
                        ),
                        textCapitalization: TextCapitalization.characters,
                        textInputAction: TextInputAction.search,
                        validator: (value) {
                          final number =
                              TrackingResult.normalizeNumber(value ?? '');
                          return TrackingResult.isValidNumber(number)
                              ? null
                              : 'Enter a valid waybill number.';
                        },
                        onFieldSubmitted: (_) => submit(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: submit,
                      child: const Text('Track parcel'),
                    ),
                    if (lookup != null) ...[
                      const SizedBox(height: 24),
                      Semantics(
                        liveRegion: true,
                        child: lookup.when(
                          skipLoadingOnRefresh: false,
                          loading: () => const LinearProgressIndicator(
                            semanticsLabel: 'Looking up parcel',
                          ),
                          error: (_, stackTrace) => _LookupMessage(
                            message: 'Could not complete the lookup.',
                            retry: retry,
                          ),
                          data: (reply) => reply.fold(
                            (failure) => _LookupMessage(
                              message: failure.message,
                              retry: failure is OrderNotFoundFailure
                                  ? null
                                  : retry,
                            ),
                            _TrackingResultCard.new,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LookupMessage extends StatelessWidget {
  const _LookupMessage({required this.message, this.retry});

  final String message;
  final VoidCallback? retry;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message),
          if (retry != null)
            TextButton(onPressed: retry, child: const Text('Retry')),
        ],
      );
}

class _TrackingResultCard extends StatelessWidget {
  const _TrackingResultCard(this.result);

  final TrackingResult result;

  @override
  Widget build(BuildContext context) {
    final updatedAt =
        DateFormat.yMMMd().add_jm().format(result.updatedAt.toLocal());
    final textTheme = Theme.of(context).textTheme;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(result.trackingNumber, style: textTheme.labelLarge),
            const SizedBox(height: 8),
            Text(result.status.label, style: textTheme.titleLarge),
            const SizedBox(height: 8),
            Text('Updated $updatedAt'),
          ],
        ),
      ),
    );
  }
}
