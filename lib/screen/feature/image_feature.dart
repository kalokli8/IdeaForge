import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lottie/lottie.dart';

import '../../bloc/image/image_bloc.dart';
import '../../bloc/image/image_event.dart';
import '../../bloc/image/image_state.dart';
import '../../helper/my_dialog.dart';
import '../../widget/error_widget.dart';
import '../../widget/custom_loading.dart';
import '../../widget/image_history_drawer.dart';

class ImageFeature extends StatefulWidget {
  const ImageFeature({super.key});

  @override
  State<ImageFeature> createState() => _ImageFeatureState();
}

class _ImageFeatureState extends State<ImageFeature> {
  ImageStatus? _previousStatus;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final imageBloc = ImageBloc();
        // Load the most recent session when the image feature is opened
        imageBloc.add(const ImageLoadMostRecentSession());
        return imageBloc;
      },
      child: Scaffold(
        //app bar
        appBar: AppBar(
          title: const Text('AI Image Creator'),
          actions: [
            // Share button (only show when there's a valid image)
            BlocBuilder<ImageBloc, ImageState>(
              builder: (context, state) {
                return (state.status == ImageStatus.complete &&
                        state.url.isNotEmpty)
                    ? IconButton(
                        padding: EdgeInsets.only(right: 6.w),
                        onPressed: () {
                          // Remove focus from TextFormField to dismiss keyboard
                          final imageBloc = context.read<ImageBloc>();
                          imageBloc.textFieldFocusNode.unfocus();
                          // Also use FocusScope to ensure complete unfocus
                          FocusScope.of(context).unfocus();
                          imageBloc.add(const ImageShareRequested());
                        },
                        icon: const Icon(Icons.share))
                    : const SizedBox();
              },
            ),
            // History button
            Builder(
              builder: (context) => IconButton(
                icon: const Icon(Icons.history),
                onPressed: () {
                  // Remove focus from TextFormField to dismiss keyboard
                  final imageBloc = context.read<ImageBloc>();
                  imageBloc.textFieldFocusNode.unfocus();
                  // Also use FocusScope to ensure complete unfocus
                  FocusScope.of(context).unfocus();
                  // Open drawer immediately after unfocus
                  Scaffold.of(context).openEndDrawer();
                },
              ),
            ),
          ],
        ),

        //body
        body: BlocListener<ImageBloc, ImageState>(
          listener: (context, state) {
            // Handle loading dialogs for download/share operations
            if (state.status == ImageStatus.downloading ||
                state.status == ImageStatus.sharing) {
              MyDialog.showLoadingDialog(context);
            }
            // Only show success message if we were previously downloading or sharing
            // and the operation was actually successful (not cancelled)
            else if (state.status == ImageStatus.complete &&
                (_previousStatus == ImageStatus.downloading ||
                    _previousStatus == ImageStatus.sharing) &&
                state.showSuccessMessage) {
              MyDialog.hideLoadingDialog(context);
              MyDialog.success(context, 'Operation completed successfully!');
            }
            // Hide loading dialog even if operation was cancelled
            else if (state.status == ImageStatus.complete &&
                (_previousStatus == ImageStatus.downloading ||
                    _previousStatus == ImageStatus.sharing) &&
                !state.showSuccessMessage) {
              MyDialog.hideLoadingDialog(context);
            }
            // Handle errors
            else if (state.status == ImageStatus.error) {
              MyDialog.hideLoadingDialog(context);
              MyDialog.error(
                  context, state.errorMessage ?? 'Something went wrong!');
            }

            // Update previous status
            _previousStatus = state.status;
          },
          child: BlocBuilder<ImageBloc, ImageState>(
            builder: (context, state) {
              final imageBloc = context.read<ImageBloc>();
              return ListView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.only(
                    top: 20.h, bottom: 100.h, left: 16.w, right: 16.w),
                children: [
                  //text field with positioned button
                  Stack(
                    children: [
                      TextFormField(
                        controller: imageBloc.textController,
                        focusNode: imageBloc.textFieldFocusNode,
                        textAlign: TextAlign.left,
                        minLines: 2,
                        maxLines: null,
                        onTapOutside: (event) {
                          imageBloc.textFieldFocusNode.unfocus();
                        },
                        style: TextStyle(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.white
                              : Theme.of(context).textTheme.bodyLarge?.color,
                        ),
                        decoration: InputDecoration(
                            hintText:
                                'Forge anything wonderful & innovative\nI will create the image for you 😃',
                            hintStyle: TextStyle(
                              fontSize: 13.5.sp,
                              color: Theme.of(context).brightness ==
                                      Brightness.dark
                                  ? Colors.white.withValues(alpha: 0.7)
                                  : Theme.of(context)
                                      .textTheme
                                      .bodyLarge
                                      ?.color
                                      ?.withValues(alpha: 0.6),
                            ),
                            contentPadding: EdgeInsets.only(
                              left: 16.w,
                              right: 60.w, // Make space for button
                              top: 12.h,
                              bottom: 12.h,
                            ),
                            border: OutlineInputBorder(
                                borderRadius:
                                    BorderRadius.all(Radius.circular(10.r)))),
                      ),

                      // Create button positioned at bottom right
                      Positioned(
                        right: 8.w,
                        bottom: 8.h,
                        child: Container(
                          width: 40.w,
                          height: 40.h,
                          decoration: BoxDecoration(
                            color: Theme.of(context).primaryColor,
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            onPressed: () {
                              final prompt =
                                  imageBloc.textController.text.trim();

                              // Enhanced input validation
                              if (prompt.isEmpty) {
                                MyDialog.info(
                                    context, 'Please enter an image prompt!');
                                return;
                              }

                              if (prompt.length < 2) {
                                MyDialog.info(context,
                                    'Prompt must be at least 2 characters long!');
                                return;
                              }

                              if (prompt.length > 1000) {
                                MyDialog.info(context,
                                    'Prompt must be less than 1000 characters!');
                                return;
                              }

                              // Clear the text field
                              imageBloc.textController.clear();

                              // Create the image
                              imageBloc.add(ImageCreateRequested(prompt));
                            },
                            icon: Icon(
                              Icons.add,
                              color: Colors.white,
                              size: 20.sp,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  //ai image
                  Container(
                      height: 0.5.sh,
                      margin: EdgeInsets.symmetric(vertical: 15.h),
                      alignment: Alignment.center,
                      child: _aiImage(state)),

                  state.imageList.isEmpty
                      ? const SizedBox()
                      : SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          padding: EdgeInsets.only(bottom: 30.h),
                          physics: const BouncingScrollPhysics(),
                          child: Wrap(
                            spacing: 10.w,
                            children: state.imageList
                                .map((imageUrl) => InkWell(
                                      onTap: () {
                                        imageBloc
                                            .add(ImageUrlChanged(imageUrl));
                                      },
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.all(
                                            Radius.circular(8.r)),
                                        child: CachedNetworkImage(
                                          imageUrl: imageUrl,
                                          height: 100.h,
                                          errorWidget: (context, url, error) =>
                                              const SizedBox(),
                                        ),
                                      ),
                                    ))
                                .toList(),
                          ),
                        ),
                ],
              );
            },
          ),
        ),

        // Image history drawer
        endDrawer: const ImageHistoryDrawer(),
      ),
    );
  }

  Widget _aiImage(ImageState state) => ClipRRect(
        borderRadius: BorderRadius.all(Radius.circular(10.r)),
        child: _buildImageWidget(state),
      );

  Widget _buildImageWidget(ImageState state) {
    switch (state.status) {
      case ImageStatus.none:
        return Lottie.asset('assets/lottie/ai_image.json', height: 0.3.sh);
      case ImageStatus.complete:
        return CachedNetworkImage(
          imageUrl: state.url,
          placeholder: (context, url) => const CustomLoading(),
          errorWidget: (context, url, error) => const SizedBox(),
        );
      case ImageStatus.loading:
        return const CustomLoading();
      case ImageStatus.downloading:
        return const CustomLoading();
      case ImageStatus.sharing:
        return const CustomLoading();
      case ImageStatus.error:
        return ApiErrorWidget(
          message: state.errorMessage ?? 'Failed to load image',
          onRetry: () {
            // Retry the last operation
            final imageBloc = context.read<ImageBloc>();
            if (imageBloc.textController.text.trim().isNotEmpty) {
              imageBloc.add(
                  ImageCreateRequested(imageBloc.textController.text.trim()));
            }
          },
        );
    }
  }
}
