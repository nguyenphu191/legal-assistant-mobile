import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';

class ChatInput extends StatefulWidget {
  final TextEditingController controller;
  final Function(String) onSendMessage;
  final bool isEnabled;
  final bool isComposing;
  final Function(bool)? onComposingChanged;

  const ChatInput({
    super.key,
    required this.controller,
    required this.onSendMessage,
    this.isEnabled = true,
    this.isComposing = false,
    this.onComposingChanged,
  });

  @override
  State<ChatInput> createState() => _ChatInputState();
}

class _ChatInputState extends State<ChatInput> {
  final FocusNode _focusNode = FocusNode();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    _focusNode.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    final hasText = widget.controller.text.trim().isNotEmpty;

    if (_hasText != hasText) {
      setState(() {
        _hasText = hasText;
      });
      widget.onComposingChanged?.call(hasText);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Attachment button
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: widget.isEnabled ? _showAttachmentOptions : null,
            color: AppColors.onSurfaceVariant,
          ),

          // Text input field
          Expanded(
            child: Container(
              constraints: const BoxConstraints(maxHeight: 120),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(25),
              ),
              child: TextField(
                controller: widget.controller,
                focusNode: _focusNode,
                enabled: widget.isEnabled,
                maxLines: null,
                maxLength: AppConstants.maxMessageLength,
                textInputAction: TextInputAction.newline,
                decoration: const InputDecoration(
                  hintText: 'Nhập tin nhắn...',
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  counterText: '', // Hide character counter
                ),
                onSubmitted: _hasText ? _handleSubmit : null,
              ),
            ),
          ),

          const SizedBox(width: 8),

          // Send button
          _buildSendButton(),
        ],
      ),
    );
  }

  Widget _buildSendButton() {
    return Container(
      decoration: BoxDecoration(
        color: _hasText && widget.isEnabled
            ? AppColors.primary
            : AppColors.surfaceVariant,
        shape: BoxShape.circle,
      ),
      child: IconButton(
        icon: widget.isEnabled
            ? Icon(
                _hasText ? Icons.send : Icons.mic,
                color: _hasText && widget.isEnabled
                    ? Colors.white
                    : AppColors.onSurfaceVariant,
              )
            : const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
        onPressed: _hasText && widget.isEnabled
            ? () => _handleSubmit(widget.controller.text)
            : (_hasText ? null : _handleVoiceInput),
      ),
    );
  }

  void _handleSubmit(String text) {
    if (text.trim().isNotEmpty && widget.isEnabled) {
      widget.onSendMessage(text.trim());
      widget.controller.clear();
      _focusNode.requestFocus();
    }
  }

  void _handleVoiceInput() {
    // TODO: Implement voice input
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Tính năng ghi âm sẽ được bổ sung sau'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showAttachmentOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Đính kèm tệp',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildAttachmentOption(
                  icon: Icons.photo,
                  label: 'Ảnh',
                  color: Colors.blue,
                  onTap: _handleImagePicker,
                ),
                _buildAttachmentOption(
                  icon: Icons.description,
                  label: 'Tài liệu',
                  color: Colors.green,
                  onTap: _handleDocumentPicker,
                ),
                _buildAttachmentOption(
                  icon: Icons.camera_alt,
                  label: 'Camera',
                  color: Colors.orange,
                  onTap: _handleCamera,
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildAttachmentOption({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: color,
              size: 28,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  void _handleImagePicker() {
    Navigator.pop(context);
    // TODO: Implement image picker
    _showFeatureNotAvailable();
  }

  void _handleDocumentPicker() {
    Navigator.pop(context);
    // TODO: Implement document picker
    _showFeatureNotAvailable();
  }

  void _handleCamera() {
    Navigator.pop(context);
    // TODO: Implement camera
    _showFeatureNotAvailable();
  }

  void _showFeatureNotAvailable() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content:
            Text('Tính năng này sẽ được bổ sung trong phiên bản tiếp theo'),
        duration: Duration(seconds: 2),
      ),
    );
  }
}
