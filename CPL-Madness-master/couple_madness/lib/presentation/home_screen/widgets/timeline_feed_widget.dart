import '../../../core/app_export.dart';
import '../../../models/moment.dart';
import '../../../services/supabase_service.dart';

class TimelineFeedWidget extends StatefulWidget {
  final AnimationController entranceController;
  final bool isTablet;

  const TimelineFeedWidget({
    super.key,
    required this.entranceController,
    this.isTablet = false,
  });

  @override
  State<TimelineFeedWidget> createState() => _TimelineFeedWidgetState();
}

class _TimelineFeedWidgetState extends State<TimelineFeedWidget> {
  List<Moment> _moments = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadMoments();
  }

  Future<void> _loadMoments() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final data = await SupabaseService.instance.getMoments();
      final currentUserId = SupabaseService.instance.currentUser?.id;

      if (mounted) {
        setState(() {
          _moments = data.map((map) {
            final moment = Moment.fromMap(map);
            // Check if the moment belongs to the current user
            moment.isLiked = false; // Will be enhanced with a likes table later
            return moment;
          }).toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Failed to load moments';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _refresh() async {
    await _loadMoments();
  }

  void _toggleLike(int index) {
    final moment = _moments[index];
    setState(() {
      moment.isLiked = !moment.isLiked;
      moment.isLiked ? moment.heartCount++ : moment.heartCount--;
    });
    // Fire and forget - update on server
    SupabaseService.instance.toggleLike(moment.id, moment.isLiked);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const TimelineSkeletonWidget();
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: AppTheme.textMuted),
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: AppTheme.textSecondary)),
            const SizedBox(height: 12),
            TextButton(
              onPressed: _refresh,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_moments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.photo_library_outlined, size: 64, color: AppTheme.textMuted),
            const SizedBox(height: 16),
            const Text(
              'No moments yet',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Share your first moment with your partner!',
              style: TextStyle(
                fontSize: 13,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    if (widget.isTablet) {
      return _buildTabletGrid();
    }
    return _buildPhoneList();
  }

  Widget _buildPhoneList() {
    return RefreshIndicator(
      color: AppTheme.primary,
      onRefresh: _refresh,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        itemCount: _moments.length + 1, // +1 for header
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 0, 8),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.primary.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.timeline_rounded, size: 16, color: AppTheme.primary),
                        SizedBox(width: 6),
                        Text(
                          'Timeline',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }
          return _StaggeredItem(
            index: index - 1,
            controller: widget.entranceController,
            child: _MomentCard(
              moment: _moments[index - 1],
              onLike: () => _toggleLike(index - 1),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTabletGrid() {
    return RefreshIndicator(
      color: AppTheme.primary,
      onRefresh: _refresh,
      child: GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 0.75,
        ),
        itemCount: _moments.length,
        itemBuilder: (context, index) {
          return _MomentCard(
            moment: _moments[index],
            onLike: () => _toggleLike(index),
          );
        },
      ),
    );
  }
}

class _StaggeredItem extends StatelessWidget {
  final int index;
  final AnimationController controller;
  final Widget child;

  const _StaggeredItem({
    required this.index,
    required this.controller,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final delay = (index * 0.15).clamp(0.0, 0.6);
    final begin = delay;
    final end = (delay + 0.4).clamp(0.0, 1.0);

    final animation = CurvedAnimation(
      parent: controller,
      curve: Interval(begin, end, curve: Curves.easeOutCubic),
    );

    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        return Transform.translate(
          offset: Offset(0, 30 * (1 - animation.value)),
          child: Opacity(opacity: animation.value, child: child),
        );
      },
    );
  }
}

class _MomentCard extends StatefulWidget {
  final Moment moment;
  final VoidCallback onLike;

  const _MomentCard({required this.moment, required this.onLike});

  @override
  State<_MomentCard> createState() => _MomentCardState();
}

class _MomentCardState extends State<_MomentCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _heartController;
  late Animation<double> _heartScale;

  @override
  void initState() {
    super.initState();
    _heartController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _heartScale =
        TweenSequence([
          TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.4), weight: 50),
          TweenSequenceItem(tween: Tween(begin: 1.4, end: 1.0), weight: 50),
        ]).animate(
          CurvedAnimation(
            parent: _heartController,
            curve: Curves.easeInOutBack,
          ),
        );
  }

  @override
  void dispose() {
    _heartController.dispose();
    super.dispose();
  }

  void _handleLike() {
    widget.onLike();
    _heartController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = SupabaseService.instance.currentUser?.id;
    final isCurrentUser = widget.moment.userId == currentUserId;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border(
          left: BorderSide(
            color: isCurrentUser
                ? AppTheme.secondary
                : AppTheme.primary,
            width: 3,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppTheme.surfaceVariant,
                  child: ClipOval(
                    child: CustomImageWidget(
                      imageUrl: 'https://images.pexels.com/photos/1681010/pexels-photo-1681010.jpeg',
                      width: 40,
                      height: 40,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isCurrentUser ? 'You' : 'Partner',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      Text(
                        widget.moment.timeAgo,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(
                    Icons.more_horiz_rounded,
                    size: 18,
                    color: AppTheme.textMuted,
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  padding: EdgeInsets.zero,
                ),
              ],
            ),
          ),
          // Image
          if (widget.moment.imageUrl != null)
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(4),
              ),
              child: CustomImageWidget(
                imageUrl: widget.moment.imageUrl!,
                width: double.infinity,
                height: 200,
                fit: BoxFit.cover,
              ),
            ),
          // Caption
          if (widget.moment.text.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
              child: Text(
                widget.moment.text,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.textPrimary,
                  height: 1.5,
                ),
              ),
            ),
          // Actions
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 6, 8, 10),
            child: Row(
              children: [
                InkWell(
                  onTap: _handleLike,
                  customBorder: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 6,
                    ),
                    child: Row(
                      children: [
                        AnimatedBuilder(
                          animation: _heartScale,
                          builder: (_, __) => Transform.scale(
                            scale: _heartScale.value,
                            child: Icon(
                              widget.moment.isLiked
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              size: 20,
                              color: widget.moment.isLiked
                                  ? AppTheme.primary
                                  : AppTheme.textMuted,
                            ),
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '${widget.moment.heartCount}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: widget.moment.isLiked
                                ? AppTheme.primary
                                : AppTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                InkWell(
                  onTap: () {},
                  customBorder: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 6,
                    ),
                    child: Row(
                      children: const [
                        Icon(
                          Icons.chat_bubble_outline_rounded,
                          size: 18,
                          color: AppTheme.textMuted,
                        ),
                        SizedBox(width: 5),
                        Text(
                          'Reply',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}