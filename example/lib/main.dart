import 'package:example/src/features/mindmap/domain/repository/mindmap_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_mind_map/flutter_mind_map.dart';
import 'package:modal_bottom_sheet/modal_bottom_sheet.dart';
import 'package:flutter/foundation.dart' as foundation;
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const MyHomePage(title: 'Flutter MINDMAP Demo'),
    );
  }
}

///
class MyHomePage extends StatefulWidget {
  const MyHomePage({required this.title, super.key});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  late MindMapController mindmapController;

  late Future<void> _future;

  @override
  void initState() {
    super.initState();

    // Initialize the MindMapController
    mindmapController = MindMapController(
      config: MindMapConfig(
        orientation: TreeLayoutOrientation.centerOutward,
        levelSeparation: 120,
        siblingSeparationFactor: 1.1,
        subtreeSeparationFactor: 1.1,
      ),
    );

    mindmapController.config = mindmapController.config.copyWith(
      lightTheme: mindmapController.config.lightTheme.copyWith(
        levelBorderRadiuses: [
          BorderRadius.all(Radius.circular(20)), // Root
          BorderRadius.all(Radius.circular(16)), // Level 1
          BorderRadius.all(Radius.circular(32)), // Level 2
          BorderRadius.all(Radius.circular(16)), // Level 3
          BorderRadius.all(Radius.circular(16)), // Level 4
          BorderRadius.all(Radius.circular(16)), // Level 5
          BorderRadius.all(Radius.circular(16)), // Level 6
        ],
      ),
    );
    _future = _loadData();
  }

  Future<void> _loadData() async {
    final repo = MindmapRepository.create();

    final cachedMindmap = await repo.getMindmap("mindmap12");

    if (cachedMindmap != null) {
      mindmapController.init(cachedMindmap, MediaQuery.sizeOf(context));
      return;
    }

    final mindmapData = await repo.createMindmap(testingText);

    mindmapController.init(mindmapData, MediaQuery.sizeOf(context));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        constraints: const BoxConstraints.expand(),
        child: FutureBuilder(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            } else {
              return Stack(
                alignment: Alignment.center,
                children: [
                  MindMap(
                    controller: mindmapController,
                    key: ValueKey('testing'),
                    onElementPressed: (_, position, element) async {
                      debugPrint(
                          'Main Element "${element.text} - level: ${element.level}" text pressed');

                      _displayElementMenu(element);
                    },
                  ),
                ],
              );
            }
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    mindmapController.dispose();
    super.dispose();
  }

  /// Display a drop down menu when tapping on an element
  void _displayElementMenu(
    NodeElement element,
  ) {
    if (foundation.kIsWeb) {
      // Hiển thị dialog cho Web
      showDialog(
        context: context,
        builder: (ctx) => Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            width: 500, // Giới hạn chiều rộng cho dialog trên web
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.9,
              maxHeight: MediaQuery.of(context).size.height * 0.8,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: Theme.of(context).colorScheme.surface,
              boxShadow: kElevationToShadow[6],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: NodeMenuSheet(
                element: element,
                mindMapController: mindmapController,
              ),
            ),
          ),
        ),
      );
    } else {
      showMaterialModalBottomSheet(
        context: context,
        enableDrag: true,
        isDismissible: true,
        useRootNavigator: true,
        backgroundColor: Colors.transparent,
        animationCurve: Curves.fastOutSlowIn,
        duration: const Duration(milliseconds: 400),
        builder: (ctx) {
          return NodeMenuSheet(
            element: element,
            mindMapController: mindmapController,
          );
        },
      );
    }
  }
}

class NodeMenuSheet extends StatefulWidget {
  const NodeMenuSheet(
      {super.key, required this.element, required this.mindMapController});

  final NodeElement element;
  final MindMapController mindMapController;

  @override
  State<NodeMenuSheet> createState() => _NodeMenuSheetState();
}

class _NodeMenuSheetState extends State<NodeMenuSheet> {
  NodeElement get element => widget.element;
  MindMapController get mindmapController => widget.mindMapController;

  PageController pageController = PageController();

  @override
  Widget build(BuildContext context) {
    return Container(
      // padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      width: MediaQuery.sizeOf(context).width,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.65,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Theme.of(context).colorScheme.surface,
        boxShadow: kElevationToShadow[6],
      ),
      child: PageView(
        physics: const NeverScrollableScrollPhysics(),
        controller: pageController,
        children: [
          Page0(
            element: element,
            mindmapController: mindmapController,
            onAddChild: () {
              pageController.animateToPage(
                1,
                duration: Duration(milliseconds: 200),
                curve: Curves.easeIn,
              );
            },
            onEdit: () {
              pageController.animateToPage(
                2,
                duration: Duration(milliseconds: 200),
                curve: Curves.easeIn,
              );
            },
          ),
          Page1(
            element: element,
            mindmapController: mindmapController,
          ),
          Page1(
            element: element,
            mindmapController: mindmapController,
            isEditable: true,
          ),
        ],
      ),
    );
  }
}

class Page0 extends StatelessWidget {
  const Page0({
    super.key,
    required this.element,
    required this.mindmapController,
    this.onEdit,
    this.onAddChild,
  });

  final NodeElement element;
  final MindMapController mindmapController;
  final VoidCallback? onEdit;
  final VoidCallback? onAddChild;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: element.backgroundColor,
          ),
          padding: const EdgeInsets.all(8),
          child: Text(
            element.icon,
            style: TextStyle(
              fontSize: 32,
            ),
          ),
        ),
        SizedBox(height: 4),
        Text(
          element.text,
          textAlign: TextAlign.center,
          maxLines: 8,
          style: const TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 16,
          ),
        ),
        Spacer(),
        GestureDetector(
          onTap: () {
            onAddChild?.call();
          },
          child: Container(
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(
              vertical: 4,
              horizontal: 8,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.add,
                  color: Colors.white,
                ),
                SizedBox(width: 4),
                Text(
                  'Thêm nút con',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () {
            onEdit?.call();
          },
          child: Container(
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(
              vertical: 4,
              horizontal: 8,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.edit,
                  color: Colors.white,
                ),
                SizedBox(width: 4),
                Text(
                  'Chỉnh sửa nút',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (!element.isRoot)
          TextButton(
            onPressed: () {
              mindmapController.removeElement(element);
              Navigator.of(context).pop();
            },
            child: const Text(
              'Xóa nút',
              style: TextStyle(
                color: Colors.red,
                fontSize: 16,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
      ],
    );
  }
}

class Page1 extends StatefulWidget {
  const Page1({
    super.key,
    required this.element,
    required this.mindmapController,
    this.isEditable = false,
  });

  final NodeElement element;
  final MindMapController mindmapController;
  final bool isEditable;

  @override
  State<Page1> createState() => _Page1State();
}

class _Page1State extends State<Page1> {
  NodeElement get element => widget.element;
  MindMapController get mindmapController => widget.mindmapController;

  final labelTextController = TextEditingController();
  final descriptionTextController = TextEditingController();
  String emojiText = '';

  bool isShowEmojiPicker = false;

  @override
  void initState() {
    super.initState();

    if (widget.isEditable) {
      labelTextController.text = element.text;
      descriptionTextController.text = element.description;
      emojiText = element.icon;
    }
  }

  @override
  Widget build(BuildContext context) {
    var child = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: () {
            setState(() {
              isShowEmojiPicker = !isShowEmojiPicker;
            });
          },
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: element.backgroundColor,
            ),
            padding: const EdgeInsets.all(12),
            child: emojiText.isEmpty
                ? Icon(Icons.new_label_rounded, size: 32)
                : Text(
                    emojiText,
                    style: TextStyle(
                      fontSize: 32,
                    ),
                  ),
          ),
        ),
        SizedBox(height: 4),
        Text("Label"),
        TextField(
          controller: labelTextController,
          decoration: InputDecoration(
            border: OutlineInputBorder(),
          ),
          onChanged: (value) {
            // mindmapController.updateElementText(element, value);
          },
        ),
        Text("Description"),
        TextField(
          controller: descriptionTextController,
          decoration: InputDecoration(
            border: OutlineInputBorder(),
          ),
          onChanged: (value) {
            // mindmapController.updateElementText(element, value);
          },
          maxLines: 5,
          maxLength: 500,
        ),
        ListenableBuilder(
          listenable: labelTextController,
          builder: (context, child) {
            return ActionButton(
              icon: Icons.save,
              label: widget.isEditable ? "Lưu" : "Tạo",
              onTap: (emojiText.isEmpty || labelTextController.text.isEmpty)
                  ? null
                  : () {
                      if (widget.isEditable) {
                        element.setDescription(descriptionTextController.text);
                        element.setText(labelTextController.text);
                        element.setIcon(emojiText);
                      } else {
                        mindmapController.addNewChildElement(
                          element,
                          text: labelTextController.text,
                          description: descriptionTextController.text,
                          icon: emojiText,
                        );
                      }

                      Navigator.of(context).pop();
                    },
            );
          },
        )
      ],
    );

    return AnimatedSwitcher(
      duration: Duration(milliseconds: 300),
      child: isShowEmojiPicker
          ? Padding(
              padding: const EdgeInsets.all(8.0),
              child: EmojiPicker(
                // textEditingController: iconTextController,
                // scrollController: _scrollController,
                onEmojiSelected: (category, emoji) {
                  setState(() {
                    isShowEmojiPicker = false;
                    emojiText = emoji.emoji;
                  });
                },
                config: Config(
                  height: double.infinity,
                  checkPlatformCompatibility: true,
                  viewOrderConfig: const ViewOrderConfig(),
                  emojiViewConfig: EmojiViewConfig(
                    // Issue: https://github.com/flutter/flutter/issues/28894
                    emojiSizeMax: 28 *
                        (foundation.defaultTargetPlatform == TargetPlatform.iOS
                            ? 1.2
                            : 1.0),
                  ),
                  skinToneConfig: const SkinToneConfig(),
                  categoryViewConfig: const CategoryViewConfig(),
                  bottomActionBarConfig: const BottomActionBarConfig(),
                  searchViewConfig: const SearchViewConfig(),
                ),
              ),
            )
          : child,
      // transitionBuilder: (child, animation) {
      //   return FadeTransition(
      //     opacity: animation,
      //     child: ScaleTransition(
      //       scale: animation,
      //       child: child,
      //     ),
      //   );
      // },
    );
  }

  @override
  void dispose() {
    labelTextController.dispose();
    descriptionTextController.dispose();

    super.dispose();
  }
}

// Reusable action button
class ActionButton extends StatelessWidget {
  const ActionButton({
    Key? key,
    required this.icon,
    required this.label,
    this.onTap,
  }) : super(key: key);

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.symmetric(
          vertical: 12,
          horizontal: 16,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: Theme.of(context).colorScheme.onPrimaryContainer,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onPrimaryContainer,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final _json1 = {
  "nodes": [
    {
      "id": "1",
      "name": "Artificial Intelligence (AI)",
      "parent_id": null,
      "order": 1
    },
    {"id": "2", "name": "Core Processes", "parent_id": "1"},
    {"id": "3", "name": "Applications", "parent_id": "1"},
    {"id": "4", "name": "Healthcare", "parent_id": "3"},
    {"id": "5", "name": "Transportation", "parent_id": "3"},
    {"id": "6", "name": "Education", "parent_id": "3"},
    {"id": "7", "name": "Business", "parent_id": "3"},
    {"id": "8", "name": "Ethical Considerations", "parent_id": "1"},
    {"id": "9", "name": "Future Potential", "parent_id": "1"},
    {"id": "10", "name": "Learning", "parent_id": "2"},
    {"id": "11", "name": "Reasoning", "parent_id": "2"},
    {"id": "12", "name": "Problem-solving", "parent_id": "2"},
    {"id": "13", "name": "Perception", "parent_id": "2"},
    {"id": "14", "name": "Language Understanding", "parent_id": "2"},
    {"id": "15", "name": "Medical Record Analysis", "parent_id": "4"},
    {"id": "16", "name": "Predicting Patient Outcomes", "parent_id": "4"},
    {"id": "17", "name": "Robotic Surgeries", "parent_id": "4"},
    {"id": "18", "name": "Autonomous Vehicles", "parent_id": "5"},
    {"id": "19", "name": "Route Optimization", "parent_id": "5"},
    {"id": "20", "name": "Self-driving Cars", "parent_id": "18"},
    {"id": "21", "name": "Computer Vision", "parent_id": "20"},
    {"id": "22", "name": "Machine Learning", "parent_id": "20"},
    {"id": "23", "name": "Sensor Fusion", "parent_id": "20"},
    {"id": "24", "name": "Personalized Learning", "parent_id": "6"},
    {"id": "25", "name": "Adaptive Content", "parent_id": "24"},
    {"id": "26", "name": "Knowledge Gaps", "parent_id": "24"},
    {"id": "27", "name": "Process Automation", "parent_id": "7"},
    {"id": "28", "name": "Customer Service Chatbots", "parent_id": "7"},
    {"id": "29", "name": "Data-driven Decision-making", "parent_id": "7"},
    {"id": "30", "name": "Data Privacy", "parent_id": "8"},
    {"id": "31", "name": "Algorithmic Bias", "parent_id": "8"},
    {"id": "32", "name": "Job Displacement", "parent_id": "8"},
    {"id": "33", "name": "Transparency", "parent_id": "8"},
    {"id": "34", "name": "Accountability", "parent_id": "8"},
    {"id": "35", "name": "Fairness", "parent_id": "8"},
    // {"id": "36", "name": "Responsible Development", "parent_id": "9"}
  ],
  "edges": [
    {"source_id": "2", "destination_id": "1"},
    {"source_id": "3", "destination_id": "1"},
    {"source_id": "4", "destination_id": "3"},
    {"source_id": "5", "destination_id": "3"},
    {"source_id": "6", "destination_id": "3"},
    {"source_id": "7", "destination_id": "3"},
    {"source_id": "8", "destination_id": "1"},
    {"source_id": "9", "destination_id": "1"},
    {"source_id": "10", "destination_id": "2"},
    {"source_id": "11", "destination_id": "2"},
    {"source_id": "12", "destination_id": "2"},
    {"source_id": "13", "destination_id": "2"},
    {"source_id": "14", "destination_id": "2"},
    {"source_id": "15", "destination_id": "4"},
    {"source_id": "16", "destination_id": "4"},
    {"source_id": "17", "destination_id": "4"},
    {"source_id": "18", "destination_id": "5"},
    {"source_id": "19", "destination_id": "5"},
    {"source_id": "20", "destination_id": "18"},
    {"source_id": "21", "destination_id": "20"},
    {"source_id": "22", "destination_id": "20"},
    {"source_id": "23", "destination_id": "20"},
    {"source_id": "24", "destination_id": "6"},
    {"source_id": "25", "destination_id": "24"},
    {"source_id": "26", "destination_id": "24"},
    {"source_id": "27", "destination_id": "7"},
    {"source_id": "28", "destination_id": "7"},
    {"source_id": "29", "destination_id": "7"},
    {"source_id": "30", "destination_id": "8"},
    {"source_id": "31", "destination_id": "8"},
    {"source_id": "32", "destination_id": "8"},
    {"source_id": "33", "destination_id": "8"},
    {"source_id": "34", "destination_id": "8"},
    {"source_id": "35", "destination_id": "8"},
    // {"source_id": "36", "destination_id": "9"}
  ]
};

final testingText = '''
Hệ thống ABS (Anti-lock Braking System – hệ thống chống bó cứng phanh) có tác dụng rất rõ rệt khi trời mưa hoặc khi mặt đường trơn trượt. Cụ thể:

✅ Tác dụng của ABS khi trời mưa:
	1.	Ngăn bánh xe bị bó cứng khi phanh gấp
Khi mặt đường trơn trượt (do mưa, bùn, nước…), nếu phanh gấp mà không có ABS, bánh xe dễ bị khóa cứng và trượt dài, mất kiểm soát. ABS giúp bánh xe vẫn quay đều khi phanh, tránh hiện tượng này.
	2.	Duy trì khả năng lái khi phanh
Không giống như phanh thường, ABS cho phép bạn vẫn có thể đánh lái trong khi đang phanh gấp – điều này rất quan trọng nếu bạn cần tránh chướng ngại vật trong điều kiện trời mưa.
	3.	Giảm nguy cơ trượt xe hoặc mất lái
ABS giúp xe bám đường tốt hơn trong điều kiện ướt hoặc trơn trượt, từ đó giảm nguy cơ understeer (xe lao thẳng) hoặc oversteer (đuôi xe văng).

🔍 Lưu ý:
	•	ABS không giúp giảm quãng đường phanh trong mọi trường hợp. Trên mặt đường trơn, quãng đường có thể vẫn dài, nhưng bạn giữ được kiểm soát xe – đó là điểm quan trọng nhất.
	•	ABS phát huy hiệu quả tối đa khi kết hợp với lốp tốt và tốc độ phù hợp.

Nếu bạn đang lái xe trong mưa, hãy phanh sớm hơn bình thường, giữ khoảng cách và đừng ỷ lại hoàn toàn vào ABS. Hệ thống này giúp bảo vệ bạn, nhưng thói quen lái xe an toàn vẫn là điều quan trọng nhất.
''';
