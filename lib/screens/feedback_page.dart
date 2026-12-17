import 'package:flutter/material.dart';
import 'package:my_app/gen_l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:my_app/config/app_release.dart';
import 'package:my_app/services/feedback_service.dart';
import 'package:my_app/utils/feedback_text.dart';
import 'package:image_picker/image_picker.dart';

class FeedbackPage extends StatefulWidget {
  const FeedbackPage({super.key, this.submit, this.copyReport});
  final Future<bool> Function(FeedbackDraft)? submit;
  final Future<void> Function(String)? copyReport;
  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  final _form = GlobalKey<FormState>();
  final _subject = TextEditingController();
  final _description = TextEditingController();
  String _category = 'general';
  String? _status;
  Uint8List? _screenshot;
  bool _sent = false;
  bool _includeVersion = true, _busy = false, _allowPop = false;
  bool _confirmingLeave = false;
  String get _language => Localizations.localeOf(context).languageCode;
  String text(String key) => feedbackText(key, _language);
  bool get _dirty =>
      !_sent &&
      (_subject.text.trim().isNotEmpty ||
          _description.text.trim().isNotEmpty ||
          _screenshot != null);

  @override
  void initState() {
    super.initState();
    _subject.addListener(_changed);
    _description.addListener(_changed);
  }

  void _changed() {
    if (mounted) setState(() => _status = null);
  }

  @override
  void dispose() {
    _subject.dispose();
    _description.dispose();
    super.dispose();
  }

  FeedbackDraft get _draft => FeedbackDraft(
    description: _description.text,
    subject: _subject.text,
    category: _category,
    language: _language,
    includeVersion: _includeVersion,
    screenshot: _screenshot,
  );

  Future<void> _attach() async {
    if (_busy || _sent) return;
    setState(() => _busy = true);
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
        requestFullMetadata: false,
      );
      if (file == null) return;
      if (await file.length() > FeedbackDraft.maxScreenshotBytes)
        throw const FeedbackFailure('imageInvalid');
      final bytes = await file.readAsBytes();
      if (mounted)
        setState(() {
          _screenshot = bytes;
          _status = null;
        });
    } catch (_) {
      if (mounted) setState(() => _status = 'imageInvalid');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submit() async {
    if (_sent || _busy || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _status = null;
    });
    try {
      final draft = _draft;
      final accepted = await (widget.submit?.call(draft) ?? draft.send());
      if (mounted)
        setState(() {
          _sent = accepted;
          _status = accepted ? 'accepted' : 'sendUnavailable';
        });
    } on FeedbackFailure catch (error) {
      if (mounted) setState(() => _status = error.messageKey);
    } catch (_) {
      if (mounted) setState(() => _status = 'sendUnavailable');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _copy() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final message = _draft.copyText;
      await (widget.copyReport?.call(message) ??
          Clipboard.setData(ClipboardData(text: message)));
      if (mounted) setState(() => _status = 'copied');
    } catch (_) {
      if (mounted) setState(() => _status = 'copyFailed');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirmLeave() async {
    if (_confirmingLeave) return;
    _confirmingLeave = true;
    final leave = await showDialog<bool>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: Text(text('discardTitle')),
            content: Text(text('discardBody')),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(text('stay')),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(text('leave')),
              ),
            ],
          ),
    );
    _confirmingLeave = false;
    if (leave != true || !mounted) return;
    _leave();
  }

  void _leave() {
    setState(() => _allowPop = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.pop(context);
    });
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _allowPop,
    onPopInvokedWithResult: (didPop, result) {
      if (!didPop && !_busy) {
        if (_dirty) {
          _confirmLeave();
        } else {
          _leave();
        }
      }
    },
    child: Scaffold(
      appBar: AppBar(title: Text(text('title'))),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Form(
              key: _form,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      text('recipient'),
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 4),
                    const SelectableText(FeedbackDraft.recipient),
                    const SizedBox(height: 24),
                    DropdownButtonFormField<String>(
                      key: const ValueKey('feedback-category'),
                      initialValue: _category,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: text('category'),
                        border: const OutlineInputBorder(),
                      ),
                      items: [
                        for (final value in FeedbackDraft.categories)
                          DropdownMenuItem(
                            value: value,
                            child: Text(text(value)),
                          ),
                      ],
                      onChanged:
                          _busy || _sent
                              ? null
                              : (value) => setState(() {
                                _category = value!;
                                _status = null;
                              }),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      key: const ValueKey('feedback-subject'),
                      controller: _subject,
                      enabled: !_busy && !_sent,
                      maxLength: 100,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: text('subject'),
                        border: const OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      key: const ValueKey('feedback-description'),
                      controller: _description,
                      enabled: !_busy && !_sent,
                      minLines: 6,
                      maxLines: 12,
                      maxLength: 4000,
                      keyboardType: TextInputType.multiline,
                      decoration: InputDecoration(
                        labelText: text('description'),
                        hintText:
                            AppRelease.protocol == 'pvtb'
                                ? AppLocalizations.of(context)!.studyIssue
                                : null,
                        hintMaxLines: 5,
                        alignLabelWithHint: true,
                        border: const OutlineInputBorder(),
                      ),
                      validator:
                          (value) =>
                              value == null || value.trim().isEmpty
                                  ? text('required')
                                  : null,
                    ),
                    Text(
                      text('privacy'),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 12),
                    CheckboxListTile(
                      key: const ValueKey('feedback-version'),
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      value: _includeVersion,
                      title: Text(text('includeVersion')),
                      subtitle: Text('${text('version')}: ${AppRelease.label}'),
                      onChanged:
                          _busy || _sent
                              ? null
                              : (value) =>
                                  setState(() => _includeVersion = value!),
                    ),
                    const SizedBox(height: 16),
                    if (_screenshot != null) ...[
                      Image.memory(
                        _screenshot!,
                        height: 100,
                        errorBuilder:
                            (_, __, ___) => Text(text('imageInvalid')),
                      ),
                      TextButton.icon(
                        onPressed:
                            _busy || _sent
                                ? null
                                : () => setState(() => _screenshot = null),
                        icon: const Icon(Icons.delete_outline),
                        label: Text(text('removeImage')),
                      ),
                    ] else
                      TextButton.icon(
                        onPressed: _busy || _sent ? null : _attach,
                        icon: const Icon(Icons.attach_file),
                        label: Text(text('addImage')),
                      ),
                    FilledButton.icon(
                      key: const ValueKey('feedback-send'),
                      onPressed: _busy || _sent ? null : _submit,
                      icon: Icon(_sent ? Icons.check : Icons.send_outlined),
                      label: Text(text('send')),
                    ),
                    TextButton.icon(
                      key: const ValueKey('feedback-copy'),
                      onPressed: _busy ? null : _copy,
                      icon: const Icon(Icons.copy_outlined),
                      label: Text(text('copy')),
                    ),
                    if (_status != null) ...[
                      const SizedBox(height: 12),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          text(_status!),
                          key: const ValueKey('feedback-status'),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
