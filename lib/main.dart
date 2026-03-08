import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart';

void main() {
  runApp(const MaterialApp(
    title: 'Admin Dashboard',
    localizationsDelegates: [
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: [Locale('ko', 'KR')],
    locale: Locale('ko', 'KR'),
    home: AdminDashboard(),
    debugShowCheckedModeBanner: false,
    themeMode: ThemeMode.light,
  ));
}

// 1. 데이터 모델
class BusinessRecord {
  final int id;
  final String nickname;
  final String phoneNumber;
  final String bizRegNumber;
  final String ownerName;
  final String tradeName;
  final String openDate;
  final String status; // 승인대기, 승인, 반려, 미등록
  final String? requestDate;
  final String? processDate;
  bool isSelected;

  BusinessRecord({
    required this.id,
    required this.nickname,
    required this.phoneNumber,
    required this.bizRegNumber,
    required this.ownerName,
    required this.tradeName,
    required this.openDate,
    required this.status,
    this.requestDate,
    this.processDate,
    this.isSelected = false,
  });
}

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  DateTime? _startDate;
  DateTime? _endDate;
  int _rowsPerPage = 10;
  int _currentPage = 1;
  bool _isAllSelected = false;
  late List<BusinessRecord> _allData;

  // UI 컬러 팔레트 정의
  final Color _bgColor = const Color(0xFFF1F5F9); // Slate 100
  final Color _cardColor = Colors.white;
  final Color _textColor = const Color(0xFF1E293B); // Slate 800
  final Color _primaryColor = const Color(0xFF3B82F6); // Blue 500

  @override
  void initState() {
    super.initState();
    _allData = List.generate(20, (index) {
      int reverseId = 20 - index;
      String status;
      if (index == 0) status = "미등록";
      else if (index % 3 == 0) status = "승인대기";
      else if (index % 3 == 1) status = "승인";
      else status = "반려";

      return BusinessRecord(
        id: reverseId,
        nickname: "사용자 $reverseId",
        phoneNumber: "010-1234-${1000 + index}",
        bizRegNumber: "123-45-67890",
        ownerName: "대표자 $reverseId",
        tradeName: "상호명 $reverseId",
        openDate: "2023.10.01",
        status: status,
        requestDate: "2024.01.26\n11:30:22",
        processDate: status == "승인대기" ? "-" : "2024.01.26\n12:00:00",
      );
    });
  }

  Future<void> _pickDate(bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2101),
      locale: const Locale('ko', 'KR'),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(primary: _primaryColor),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        if (isStartDate) _startDate = picked;
        else _endDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // 앱 전체에서 뒤로가기 제스처 차단
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: _bgColor,
        body: SelectionArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 24),
                _buildSearchFilterCard(),
                const SizedBox(height: 24),
                _buildTableCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text("사업자등록증 승인관리",
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: _textColor, letterSpacing: -0.5)),
        ElevatedButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.search, size: 20),
          label: const Text("조회"),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF334155),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            elevation: 2,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchFilterCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 32,
            runSpacing: 24,
            children: [
              _buildFilterField("닉네임", 240),
              _buildFilterField("휴대폰번호", 240),
              _buildFilterDropdown("사업자등록증 등록여부", "전체", 240),
            ],
          ),
          const SizedBox(height: 28),
          Wrap(
            spacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text("기간조회", style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: _textColor)),
              const SizedBox(width: 8),
              _buildSmallDropdown("요청일시"),
              _buildDateButton(_startDate, true),
              Text("~", style: TextStyle(color: Colors.grey.shade400)),
              _buildDateButton(_endDate, false),
            ],
          ),
        ],
      ),
    );
  }

  // [수정됨] 가로 스크롤 시 뒤로가기 제스처 완벽 차단
  Widget _buildTableCard() {
    int startIndex = (_currentPage - 1) * _rowsPerPage;
    var pagedData = _allData.skip(startIndex).take(_rowsPerPage).toList();

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          _buildTableTopActions(pagedData),
          Scrollbar(
            thumbVisibility: true,
            trackVisibility: true,
            // [중요] NotificationListener로 오버스크롤 알림을 막습니다.
            child: NotificationListener<OverscrollIndicatorNotification>(
              onNotification: (OverscrollIndicatorNotification overscroll) {
                overscroll.disallowIndicator(); // 브라우저 제스처 유발하는 오버스크롤 효과 제거
                return true;
              },
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                // [중요] ClampingScrollPhysics: 스크롤 끝에서 튕기지 않고 딱 멈춤 (스와이프 뒤로가기 방지 핵심)
                physics: const ClampingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 1600),
                  child: Theme(
                    data: Theme.of(context).copyWith(dividerColor: Colors.grey.shade200),
                    child: DataTable(
                      horizontalMargin: 24,
                      columnSpacing: 20,
                      headingRowColor: MaterialStateProperty.all(const Color(0xFFF8FAFC)),
                      headingRowHeight: 56,
                      dataRowMaxHeight: 64,
                      columns: [
                        DataColumn(label: Transform.scale(
                          scale: 0.9,
                          child: Checkbox(
                            value: _isAllSelected,
                            activeColor: _primaryColor,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                            onChanged: (val) {
                              setState(() {
                                _isAllSelected = val!;
                                for (var item in pagedData) item.isSelected = _isAllSelected;
                              });
                            },
                          ),
                        )),
                        _buildFixedHeader('번호', 50),
                        _buildFixedHeader('닉네임', 100),
                        _buildFixedHeader('휴대폰번호', 120),
                        _buildFixedHeader('사업자등록번호', 130),
                        _buildFixedHeader('대표자 성명', 90),
                        _buildFixedHeader('상호', 120),
                        _buildFixedHeader('개업일자', 90),
                        _buildFixedHeader('이미지', 100),
                        _buildFixedHeader('등록상태', 80),
                        _buildFixedHeader('요청일시', 130),
                        _buildFixedHeader('처리일시', 130),
                        const DataColumn(
                            label: SizedBox(width: 140, child: Center(child: Text('관리', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13))))
                        ),
                      ],
                      rows: pagedData.map((item) => _buildDataRow(item)).toList(),
                    ),
                  ),
                ),
              ),
            ),
          ),
          _buildPaginationBar(),
        ],
      ),
    );
  }

  DataColumn _buildFixedHeader(String label, double width) {
    return DataColumn(
      label: SizedBox(
        width: width,
        child: Text(label, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Colors.grey.shade700)),
      ),
    );
  }

  DataRow _buildDataRow(BusinessRecord item) {
    return DataRow(
      selected: item.isSelected,
      color: MaterialStateProperty.resolveWith<Color?>((Set<MaterialState> states) {
        if (states.contains(MaterialState.selected)) return _primaryColor.withOpacity(0.08);
        return null;
      }),
      cells: [
        DataCell(Transform.scale(
          scale: 0.9,
          child: Checkbox(
            value: item.isSelected,
            activeColor: _primaryColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            onChanged: (val) => setState(() => item.isSelected = val!),
          ),
        )),
        DataCell(Text("${item.id}", style: const TextStyle(fontSize: 13))),
        DataCell(Text(item.nickname, style: const TextStyle(fontWeight: FontWeight.w500))),
        DataCell(Text(item.phoneNumber)),
        DataCell(Text(item.bizRegNumber, style: TextStyle(color: Colors.grey.shade600))),
        DataCell(Text(item.ownerName)),
        DataCell(Text(item.tradeName)),
        DataCell(Text(item.openDate)),
        DataCell(const Text("보기", style: TextStyle(color: Color(0xFF3B82F6), fontWeight: FontWeight.bold, decoration: TextDecoration.underline))),
        DataCell(_buildStatusBadge(item.status)),
        DataCell(SizedBox(width: 130, child: Text(item.requestDate ?? "-", style: TextStyle(fontSize: 12, color: Colors.grey.shade600, height: 1.4)))),
        DataCell(SizedBox(width: 130, child: Text(item.processDate ?? "-", style: TextStyle(fontSize: 12, color: Colors.grey.shade600, height: 1.4)))),
        DataCell(
          SizedBox(
            width: 140,
            child: item.status == "승인대기"
                ? Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildActionBtn("승인", Colors.blue.shade600, true),
                const SizedBox(width: 8),
                _buildActionBtn("반려", Colors.red.shade500, false),
              ],
            )
                : const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bg;
    Color text;

    switch (status) {
      case "승인":
        bg = const Color(0xFFDCFCE7); text = const Color(0xFF166534); break;
      case "반려":
        bg = const Color(0xFFFEE2E2); text = const Color(0xFF991B1B); break;
      case "승인대기":
        bg = const Color(0xFFDBEAFE); text = const Color(0xFF1E40AF); break;
      default:
        bg = const Color(0xFFF1F5F9); text = const Color(0xFF64748B);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(status, style: TextStyle(color: text, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildTableTopActions(List<BusinessRecord> pagedData) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
      child: Row(
        children: [
          Text("총 ${_allData.length}건", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: _textColor)),
          const SizedBox(width: 16),
          _buildDropdownButton(),
          const Text(" 건씩 보기", style: TextStyle(fontSize: 13)),
          const Spacer(),
          OutlinedButton(
            onPressed: () {},
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red.shade600,
              side: BorderSide(color: Colors.red.shade200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            ),
            child: const Text("선택 반려"),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E293B), // Slate 800
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
              ),
              child: const Text("선택 승인")
          ),
        ],
      ),
    );
  }

  // --- UI Components ---

  Widget _buildDropdownButton() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(6)),
      child: DropdownButton<int>(
        value: _rowsPerPage,
        underline: const SizedBox(),
        icon: const Icon(Icons.keyboard_arrow_down, size: 18),
        style: const TextStyle(fontSize: 13, color: Colors.black),
        items: [10, 20, 50].map((e) => DropdownMenuItem(value: e, child: Text("$e"))).toList(),
        onChanged: (v) => setState(() { _rowsPerPage = v!; _currentPage = 1; }),
      ),
    );
  }

  Widget _buildDateButton(DateTime? date, bool isStartDate) {
    return InkWell(
      onTap: () => _pickDate(isStartDate),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(date != null ? DateFormat('yyyy.MM.dd').format(date) : "yyyy.mm.dd",
                style: TextStyle(color: date != null ? _textColor : Colors.grey.shade400, fontSize: 13)),
            const SizedBox(width: 8),
            Icon(Icons.calendar_today, size: 14, color: Colors.grey.shade500),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterField(String label, double width) {
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: _textColor)),
          const SizedBox(height: 8),
          TextField(
            style: const TextStyle(fontSize: 13),
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.all(14),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: Colors.grey.shade300)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: Colors.grey.shade300)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: _primaryColor)),
              hintText: "입력",
              hintStyle: TextStyle(color: Colors.grey.shade400),
              filled: true,
              fillColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterDropdown(String label, String value, double width) {
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: _textColor)),
          const SizedBox(height: 8),
          DropdownButtonFormField(
            value: value,
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: BorderSide(color: Colors.grey.shade300)),
            ),
            style: const TextStyle(fontSize: 13, color: Colors.black),
            items: [value].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: (v) {},
          ),
        ],
      ),
    );
  }

  Widget _buildSmallDropdown(String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(6), color: Colors.white),
      child: DropdownButton<String>(
        value: value, underline: const SizedBox(), icon: const Icon(Icons.keyboard_arrow_down, size: 18),
        style: const TextStyle(fontSize: 13, color: Colors.black),
        items: [value].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: (v) {},
      ),
    );
  }

  Widget _buildActionBtn(String text, Color color, bool filled) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: filled ? color : Colors.transparent,
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(text, style: TextStyle(color: filled ? Colors.white : color, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildPaginationBar() {
    int totalPages = (_allData.length / _rowsPerPage).ceil();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(totalPages, (index) {
          bool isActive = _currentPage == index + 1;
          return InkWell(
            onTap: () => setState(() => _currentPage = index + 1),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: 32, height: 32,
              decoration: BoxDecoration(
                color: isActive ? _primaryColor : Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: isActive ? _primaryColor : Colors.grey.shade300),
              ),
              alignment: Alignment.center,
              child: Text("${index + 1}", style: TextStyle(color: isActive ? Colors.white : Colors.grey.shade700, fontWeight: isActive ? FontWeight.bold : FontWeight.normal)),
            ),
          );
        }),
      ),
    );
  }
}