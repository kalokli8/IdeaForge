import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../model/image_session.dart';
import '../services/image_storage_service.dart';
import '../bloc/image/image_bloc.dart';
import '../bloc/image/image_event.dart';

class ImageHistoryDrawer extends StatefulWidget {
  const ImageHistoryDrawer({super.key});

  @override
  State<ImageHistoryDrawer> createState() => _ImageHistoryDrawerState();
}

class _ImageHistoryDrawerState extends State<ImageHistoryDrawer> {
  List<ImageSession> _imageSessions = [];

  @override
  void initState() {
    super.initState();
    _loadImageSessions();
  }

  void _loadImageSessions() {
    setState(() {
      _imageSessions = ImageStorageService.getAllImageSessions();
    });
  }

  void _createNewImage() {
    // Close drawer and create new image session in ImageBloc
    Navigator.of(context).pop();
    context.read<ImageBloc>().add(const ImageCreateNewSession());
  }

  void _loadImageSession(ImageSession session) {
    // Close drawer and load the selected image session in ImageBloc
    Navigator.of(context).pop();
    context.read<ImageBloc>().add(ImageLoadSession(session.id));
  }

  void _deleteImageSession(ImageSession session) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Image'),
        content: Text('Are you sure you want to delete "${session.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              // Check if we're deleting the current session
              final imageBloc = context.read<ImageBloc>();
              final currentState = imageBloc.state;
              final isCurrentSession =
                  currentState.currentSessionId == session.id;

              ImageStorageService.deleteImageSession(session.id);
              _loadImageSessions();
              Navigator.of(context).pop();

              // If we deleted the current session, navigate to the most recent remaining session
              if (isCurrentSession) {
                final remainingSessions =
                    ImageStorageService.getAllImageSessions();
                if (remainingSessions.isNotEmpty) {
                  // Load the most recent remaining session
                  final mostRecentSession = remainingSessions.first;
                  imageBloc.add(ImageLoadSession(mostRecentSession.id));
                } else {
                  // No sessions left, create a new one
                  imageBloc.add(const ImageCreateNewSession());
                }
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 16.h,
              left: 16.w,
              right: 16.w,
              bottom: 8.h,
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Image History',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${_imageSessions.length} images',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14.sp,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _createNewImage,
                      icon: const Icon(Icons.add, color: Colors.white),
                      label: const Text(
                        'New',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Image Sessions List
          Expanded(
            child: _imageSessions.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.image_outlined,
                          size: 64.sp,
                          color: Colors.grey[400],
                        ),
                        SizedBox(height: 16.h),
                        Text(
                          'No image history yet',
                          style: TextStyle(
                            fontSize: 16.sp,
                            color: Colors.grey[600],
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          'Create your first image to see it here',
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.only(top: 4.h),
                    itemCount: _imageSessions.length,
                    itemBuilder: (context, index) {
                      final session = _imageSessions[index];
                      return ImageSessionTile(
                        session: session,
                        onTap: () => _loadImageSession(session),
                        onDelete: () => _deleteImageSession(session),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class ImageSessionTile extends StatelessWidget {
  final ImageSession session;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const ImageSessionTile({
    super.key,
    required this.session,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      leading: Container(
        width: 50.w,
        height: 50.h,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8.r),
          child: session.imageUrl.isNotEmpty
              ? CachedNetworkImage(
                  imageUrl: session.imageUrl,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    color: Colors.grey[200],
                    child: Icon(
                      Icons.image,
                      color: Colors.grey[400],
                      size: 20.sp,
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: Colors.grey[200],
                    child: Icon(
                      Icons.broken_image,
                      color: Colors.grey[400],
                      size: 20.sp,
                    ),
                  ),
                )
              : Container(
                  color: Colors.grey[200],
                  child: Icon(
                    Icons.image,
                    color: Colors.grey[400],
                    size: 20.sp,
                  ),
                ),
        ),
      ),
      title: Text(
        session.title,
        style: TextStyle(
          fontSize: 14.sp,
          fontWeight: FontWeight.w500,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 2.h),
          Text(
            session.preview,
            style: TextStyle(
              fontSize: 12.sp,
              color: Colors.grey[600],
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 2.h),
          Text(
            session.lastGenerationTime,
            style: TextStyle(
              fontSize: 11.sp,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
      trailing: PopupMenuButton<String>(
        onSelected: (value) {
          if (value == 'delete') {
            onDelete();
          }
        },
        itemBuilder: (context) => [
          const PopupMenuItem(
            value: 'delete',
            child: Row(
              children: [
                Icon(Icons.delete, color: Colors.red),
                SizedBox(width: 8),
                Text('Delete'),
              ],
            ),
          ),
        ],
      ),
      onTap: onTap,
    );
  }
}
