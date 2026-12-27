import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_image.dart';
import '../../operations/data/ai_repository.dart';
import '../../operations/data/image_edit_repository.dart';

/// One image the studio can show: the source, or something generated from it.
///
/// [storagePath] is what the editor needs to add a version to the gallery, and
/// its absence is what identifies the original — the provider's own photograph,
/// which was never staged and can never be accepted as a *new* image because it
/// is already in the gallery.
@immutable
class ImageVersion {
  /// Creates a version rendered from [displayUrl].
  const ImageVersion({
    required this.displayUrl,
    this.storagePath,
    this.instruction,
  });

  /// Address this version renders from.
  final String displayUrl;

  /// Staged object, or null for the source image.
  final String? storagePath;

  /// The instruction that produced this version, or null for the source.
  final String? instruction;

  /// Whether this is the photograph the studio started from.
  bool get isOriginal => storagePath == null;
}

/// Opens the image studio over [original] and answers the accepted version.
///
/// Returns null when the curator closed without accepting, which includes
/// having generated versions they then rejected: the objects those produced
/// stay in storage, unreferenced, because `image-edit` stages before it
/// answers and nothing here can un-upload them. Only the accepted version
/// reaches the gallery, and only the curator's own save reaches Postgres.
Future<ImageVersion?> showImageStudio(
  BuildContext context, {
  required ImageEditRepository repository,
  required String productId,
  required ImageVersion original,
}) {
  return showDialog<ImageVersion>(
    context: context,
    barrierDismissible: false,
    builder: (context) => Dialog.fullscreen(
      child: _ImageStudio(
        repository: repository,
        productId: productId,
        original: original,
      ),
    ),
  );
}

/// Prompt, generate, compare, accept — over one image and its versions.
///
/// This replaced a single prompt dialog that added whatever came back straight
/// to the gallery. The problem was not that the dialog was ugly: it was that
/// the curator was asked to commit to an edit they had not seen, and undoing it
/// meant finding the new row and removing it. Here the gallery does not change
/// until a version is accepted.
class _ImageStudio extends StatefulWidget {
  const _ImageStudio({
    required this.repository,
    required this.productId,
    required this.original,
  });

  final ImageEditRepository repository;
  final String productId;
  final ImageVersion original;

  @override
  State<_ImageStudio> createState() => _ImageStudioState();
}

class _ImageStudioState extends State<_ImageStudio> {
  late final _versions = <ImageVersion>[widget.original];
  late final _pages = PageController();
  final _instruction = TextEditingController();
  var _shown = 0;
  var _busy = false;
  String? _failure;

  @override
  void dispose() {
    _pages.dispose();
    _instruction.dispose();
    super.dispose();
  }

  /// The version the curator is looking at, which is also what a new
  /// instruction edits.
  ///
  /// Editing the visible version rather than always the original is what makes
  /// a second instruction a refinement instead of a restart.
  ImageVersion get _current => _versions[_shown];

  Future<void> _generate() async {
    final instruction = _instruction.text.trim();
    if (instruction.isEmpty || _busy) return;
    setState(() {
      _busy = true;
      _failure = null;
    });
    try {
      final generated = await widget.repository.edit(
        productId: widget.productId,
        sourceUrl: _current.displayUrl,
        instruction: instruction,
      );
      final url = await widget.repository.displayUrl(generated.storagePath);
      if (!mounted) return;
      setState(() {
        _versions.add(
          ImageVersion(
            displayUrl: url,
            storagePath: generated.storagePath,
            instruction: instruction,
          ),
        );
        _shown = _versions.length - 1;
      });
      _instruction.clear();
      // Jumps rather than animates: the new version is the answer to what was
      // just asked, and sliding past every earlier one to reach it reads as
      // navigation rather than as a result.
      _pages.jumpToPage(_shown);
    } on AiException catch (error) {
      if (mounted) setState(() => _failure = error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close_rounded),
          tooltip: l10n.cancel,
        ),
        title: Text(l10n.imageStudioTitle),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: FilledButton.icon(
              // The original is already in the gallery, so accepting it would
              // add a duplicate. Nothing to accept is the honest state of a
              // studio nobody has generated anything in yet.
              onPressed: _busy || _current.isOriginal
                  ? null
                  : () => Navigator.of(context).pop(_current),
              icon: const Icon(Icons.check_rounded),
              label: Text(l10n.imageStudioUseThis),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                PageView.builder(
                  controller: _pages,
                  itemCount: _versions.length,
                  onPageChanged: (index) => setState(() => _shown = index),
                  itemBuilder: (context, index) => Padding(
                    padding: const EdgeInsets.all(16),
                    child: LooktaImage.network(
                      _versions[index].displayUrl,
                      semanticLabel: _label(context, index),
                      borderRadius: BorderRadius.circular(18),
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                if (_busy)
                  const Positioned.fill(
                    child: ColoredBox(
                      color: Color(0x66000000),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ),
              ],
            ),
          ),
          _VersionStrip(
            versions: _versions,
            shown: _shown,
            onSelect: (index) {
              setState(() => _shown = index);
              _pages.jumpToPage(index);
            },
          ),
          _Composer(
            controller: _instruction,
            busy: _busy,
            failure: _failure,
            editing: _label(context, _shown),
            onGenerate: _generate,
          ),
        ],
      ),
    );
  }

  String _label(BuildContext context, int index) => index == 0
      ? context.l10n.imageStudioOriginal
      : context.l10n.imageStudioVersion(index);
}

/// Names every version and says which one is on screen.
///
/// A page indicator would say only *where* the curator is. The instruction is
/// what distinguishes two versions of the same photograph, so each chip carries
/// its own, and the strip doubles as the way back to the original.
class _VersionStrip extends StatelessWidget {
  const _VersionStrip({
    required this.versions,
    required this.shown,
    required this.onSelect,
  });

  final List<ImageVersion> versions;
  final int shown;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SizedBox(
      height: 62,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: versions.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final version = versions[index];
          return Center(
            child: ChoiceChip(
              selected: index == shown,
              onSelected: (_) => onSelect(index),
              avatar: Icon(
                version.isOriginal
                    ? Icons.photo_camera_outlined
                    : Icons.auto_awesome_outlined,
                size: 18,
              ),
              label: Text(
                version.isOriginal
                    ? l10n.imageStudioOriginal
                    : l10n.imageStudioVersion(index),
              ),
              tooltip: version.instruction,
            ),
          );
        },
      ),
    );
  }
}

/// Says what will be edited, takes the instruction, and reports a refusal.
class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.busy,
    required this.failure,
    required this.editing,
    required this.onGenerate,
  });

  final TextEditingController controller;
  final bool busy;
  final String? failure;
  final String editing;
  final VoidCallback onGenerate;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Which version an instruction applies to is the one thing a
            // curator cannot see from the picture alone, and getting it wrong
            // costs a provider call.
            Text(
              l10n.imageStudioEditing(editing),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            if (failure case final message?) ...[
              Text(
                message,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
              const SizedBox(height: 6),
            ],
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    enabled: !busy,
                    maxLength: 2000,
                    maxLines: 2,
                    minLines: 1,
                    decoration: InputDecoration(
                      labelText: l10n.editImageInstruction,
                      counterText: '',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Listens to the controller so an empty instruction disables
                // the button as it is typed into, without the whole studio
                // rebuilding on every keystroke.
                ListenableBuilder(
                  listenable: controller,
                  builder: (context, _) => FilledButton.tonalIcon(
                    onPressed: busy || controller.text.trim().isEmpty
                        ? null
                        : onGenerate,
                    icon: const Icon(Icons.auto_awesome_outlined),
                    label: Text(l10n.generateImage),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              l10n.generatedImageCaution,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
