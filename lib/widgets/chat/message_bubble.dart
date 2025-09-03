import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/message_model.dart';
import '../../core/theme/app_colors.dart';

class MessageBubble extends StatelessWidget {
  final MessageModel message;
  final VoidCallback? onRetry;
  
  const MessageBubble({
    super.key,
    required this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: message.isUser 
            ? MainAxisAlignment.end 
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!message.isUser) _buildAvatar(),
          
          const SizedBox(width: 8),
          
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.75,
              ),
              child: _buildMessageContent(context),
            ),
          ),
          
          const SizedBox(width: 8),
          
          if (message.isUser) _buildAvatar(),
        ],
      ),
    );
  }
  
  Widget _buildAvatar() {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: message.isUser 
            ? AppColors.primary 
            : AppColors.primaryContainer,
        shape: BoxShape.circle,
      ),
      child: Icon(
        message.isUser ? Icons.person : Icons.smart_toy,
        size: 18,
        color: message.isUser 
            ? Colors.white 
            : AppColors.primary,
      ),
    );
  }
  
  Widget _buildMessageContent(BuildContext context) {
    return Column(
      crossAxisAlignment: message.isUser 
          ? CrossAxisAlignment.end 
          : CrossAxisAlignment.start,
      children: [
        _buildMessageBubble(context),
        
        const SizedBox(height: 4),
        
        _buildMessageInfo(context),
      ],
    );
  }
  
  Widget _buildMessageBubble(BuildContext context) {
    return GestureDetector(
      onLongPress: () => _showMessageOptions(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: _getBubbleColor(context),
          borderRadius: _getBorderRadius(),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Message content
            Text(
              message.content,
              style: TextStyle(
                color: _getTextColor(context),
                fontSize: 16,
                height: 1.4,
              ),
            ),
            
            // Error indicator
            if (message.isError) ...[
              const SizedBox(height: 8),
              _buildErrorIndicator(context),
            ],
            
            // Attachments (if any)
            if (message.hasAttachments) ...[
              const SizedBox(height: 8),
              _buildAttachments(context),
            ],
          ],
        ),
      ),
    );
  }
  
  Widget _buildMessageInfo(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          message.formattedTime,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.onSurfaceVariant,
            fontSize: 12,
          ),
        ),
        
        if (message.isUser) ...[
          const SizedBox(width: 4),
          Icon(
            Icons.check,
            size: 12,
            color: AppColors.onSurfaceVariant,
          ),
        ],
      ],
    );
  }
  
  Widget _buildErrorIndicator(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.error_outline,
          size: 16,
          color: AppColors.error,
        ),
        const SizedBox(width: 8),
        Text(
          'Gửi thất bại',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.error,
          ),
        ),
        if (onRetry != null) ...[
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onRetry,
            child: Text(
              'Thử lại',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ],
    );
  }
  
  Widget _buildAttachments(BuildContext context) {
    return Column(
      children: message.attachments.map((attachment) {
        if (attachment.isImage) {
          return _buildImageAttachment(attachment);
        } else {
          return _buildDocumentAttachment(context, attachment);
        }
      }).toList(),
    );
  }
  
  Widget _buildImageAttachment(attachment) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          attachment.url,
          width: 200,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              width: 200,
              height: 150,
              color: AppColors.surfaceVariant,
              child: const Icon(Icons.broken_image),
            );
          },
        ),
      ),
    );
  }
  
  Widget _buildDocumentAttachment(BuildContext context, attachment) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.description,
            color: AppColors.primary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  attachment.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                if (attachment.size != null)
                  Text(
                    attachment.sizeFormatted,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Color _getBubbleColor(BuildContext context) {
    if (message.isUser) {
      return Theme.of(context).brightness == Brightness.dark 
          ? AppColors.userMessageBgDark
          : AppColors.userMessageBg;
    } else {
      return Theme.of(context).brightness == Brightness.dark 
          ? AppColors.assistantMessageBgDark
          : AppColors.assistantMessageBg;
    }
  }
  
  Color _getTextColor(BuildContext context) {
    if (message.isUser) {
      return Theme.of(context).brightness == Brightness.dark 
          ? AppColors.userMessageTextDark
          : AppColors.userMessageText;
    } else {
      return Theme.of(context).brightness == Brightness.dark 
          ? AppColors.assistantMessageTextDark
          : AppColors.assistantMessageText;
    }
  }
  
  BorderRadius _getBorderRadius() {
    const radius = 18.0;
    
    if (message.isUser) {
      return const BorderRadius.only(
        topLeft: Radius.circular(radius),
        topRight: Radius.circular(4),
        bottomLeft: Radius.circular(radius),
        bottomRight: Radius.circular(radius),
      );
    } else {
      return const BorderRadius.only(
        topLeft: Radius.circular(4),
        topRight: Radius.circular(radius),
        bottomLeft: Radius.circular(radius),
        bottomRight: Radius.circular(radius),
      );
    }
  }
  
  void _showMessageOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.copy),
              title: const Text('Sao chép'),
              onTap: () {
                Clipboard.setData(ClipboardData(text: message.content));
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Đã sao chép tin nhắn'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
            ),
            
            if (message.isError && onRetry != null)
              ListTile(
                leading: const Icon(Icons.refresh),
                title: const Text('Gửi lại'),
                onTap: () {
                  Navigator.pop(context);
                  onRetry?.call();
                },
              ),
          ],
        ),
      ),
    );
  }
}