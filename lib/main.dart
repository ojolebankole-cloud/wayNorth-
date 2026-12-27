import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const WayNorthApp());

const Color ink = Color(0xFF151515);
const Color grey = Color(0xFF858585);
const Color pale = Color(0xFFF4F4F3);
const Color coral = Color(0xFFF07865);
const Color coralSoft = Color(0xFFFFE8E2);
const Color green = Color(0xFF69C879);
const Color white = Colors.white;
const String avatarRoot = 'assets/images/WAYNORTH_Bible_Avatar_Library/';

class WayNorthApp extends StatelessWidget {
  const WayNorthApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'WAY/NORTH',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: pale,
      colorScheme: ColorScheme.fromSeed(seedColor: coral, surface: pale),
      fontFamily: 'Arial',
    ),
    home: const WayNorthHome(),
  );
}

class BiblicalCharacter {
  final String name, role, path, age, ageReference, testament;
  const BiblicalCharacter({
    required this.name, required this.role, required this.path,
    required this.age, required this.ageReference, required this.testament,
  });
  factory BiblicalCharacter.fromJson(Map<String,dynamic> j) => BiblicalCharacter(
    name: j['name'] ?? '', role: j['role'] ?? '', path: j['path'] ?? '',
    age: j['age'] ?? 'Not recorded in Scripture',
    ageReference: j['ageReference'] ?? '', testament: j['testament'] ?? '',
  );
  String get ageLine => age == 'Not recorded in Scripture'
      ? 'Age not recorded in Scripture'
      : 'Lifespan: $age${ageReference.isNotEmpty ? ' · $ageReference' : ''}';
}

class WayNorthHome extends StatefulWidget {
  const WayNorthHome({super.key});
  @override
  State<WayNorthHome> createState() => _WayNorthHomeState();
}

class _WayNorthHomeState extends State<WayNorthHome> with TickerProviderStateMixin {
  List<BiblicalCharacter> _characters = [];
  int _selectedCharacter = 0;
  int _desktopNav = 2;
  int _mobileNav = 1;
  late final AnimationController _roll = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 680));
  late final AnimationController _portrait = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 850));
  BiblicalCharacter? get character =>
      _characters.isEmpty ? null : _characters[_selectedCharacter];

  @override
  void initState() {
    super.initState();
    _loadCharacters();
  }

  Future<void> _loadCharacters() async {
    try {
      final raw = await rootBundle.loadString(
        '${avatarRoot}character_catalog.json');
      final data = (jsonDecode(raw) as List).cast<Map<String,dynamic>>();
      final loaded = data.map(BiblicalCharacter.fromJson).toList();
      // The first character in the dashboard is Adam, matching the current study sequence.
      loaded.sort((a,b) {
        if (a.name == 'Adam' && b.name != 'Adam') return -1;
        if (b.name == 'Adam' && a.name != 'Adam') return 1;
        return a.name.compareTo(b.name);
      });
      if (mounted) setState(() => _characters = loaded);
      _portrait.forward();
    } catch (_) {
      // The layout remains usable if the catalogue is temporarily unavailable.
    }
  }

  @override
  void dispose() { _roll.dispose(); _portrait.dispose(); super.dispose(); }

  void _animateNav() => _roll.forward(from: 0);

  void _openCharacterPicker() {
    if (_characters.isEmpty) return;
    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: const Color(0xFFF8F8F6),
        insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 26),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        child: SizedBox(
          width: 680, height: 620,
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22,20,16,14),
              child: Row(children: [
                const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('YOUR CHARACTER', style: TextStyle(fontSize:10,
                      letterSpacing:2, fontWeight:FontWeight.w700, color:grey)),
                    SizedBox(height:5),
                    Text('Choose your companion', style: TextStyle(fontSize:22,
                      fontWeight:FontWeight.w700, color:ink)),
                  ])),
                IconButton(onPressed: () => Navigator.pop(dialogContext),
                  icon: const Icon(Icons.close_rounded)),
              ]),
            ),
            Expanded(child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(18,4,18,20),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3, crossAxisSpacing: 12, mainAxisSpacing: 12,
                childAspectRatio: .78),
              itemCount: _characters.length,
              itemBuilder: (context,index) {
                final c = _characters[index];
                final active = index == _selectedCharacter;
                return InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () {
                    setState(() => _selectedCharacter = index);
                    _portrait.forward(from: 0);
                    _animateNav();
                    Navigator.pop(dialogContext);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: active ? coralSoft : white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: active ? coral : const Color(0xFFECECEA))),
                    child: Column(children: [
                      Expanded(child: Image.asset('$avatarRoot${c.path}',
                        fit: BoxFit.contain, errorBuilder: (_,__,___) =>
                          const Icon(Icons.person, size:54, color:grey))),
                      const SizedBox(height:5),
                      Text(c.name, maxLines:1, overflow:TextOverflow.ellipsis,
                        style: const TextStyle(fontSize:13, fontWeight:FontWeight.w700,color:ink)),
                      Text(c.role, maxLines:1, overflow:TextOverflow.ellipsis,
                        style: const TextStyle(fontSize:9,color:grey)),
                      if (active) const Icon(Icons.check_circle, color:coral,size:16),
                    ]),
                  ),
                );
              },
            )),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, constraints) {
    final desktop = constraints.maxWidth >= 850;
    return Scaffold(
      body: SafeArea(
        child: Stack(children: [
          Positioned.fill(child: desktop ? _desktopDashboard() : _mobileDashboard()),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: EdgeInsets.only(bottom: desktop ? 18 : 10),
              child: _NavigationDeck(
                desktop: desktop,
                selected: desktop ? _desktopNav : _mobileNav,
                roll: _roll,
                onTap: (index) {
                  setState(() {
                    if (desktop) {
                      _desktopNav = index;
                    } else {
                      _mobileNav = index;
                    }
                  });
                  _animateNav();
                  if (desktop && index == 3) {
                    _openCharacterPicker();
                  }
                },
              ),
            ),
          ),
        ]),
      ),
    );
  });

  Widget _desktopDashboard() => Padding(
    padding: const EdgeInsets.fromLTRB(26,16,26,88),
    child: Column(children: [
      _TopBar(desktop:true, onProfile:_openCharacterPicker),
      const SizedBox(height:16),
      Expanded(child: Row(crossAxisAlignment:CrossAxisAlignment.stretch, children:[
        Expanded(flex: 57, child: Column(crossAxisAlignment:CrossAxisAlignment.start, children:[
          const Text('YOUR BIBLE JOURNEY', style: TextStyle(fontSize:10,
            letterSpacing:2.2,fontWeight:FontWeight.w700,color:grey)),
          const SizedBox(height:5),
          const Text('Stay close to the Word.', style:TextStyle(
            fontSize:26,height:1.05,fontWeight:FontWeight.w700,color:ink)),
          const SizedBox(height:14),
          Expanded(flex: 6, child: _StudyPulseCard()),
          const SizedBox(height:12),
          Expanded(flex: 4, child: Row(children:[
            Expanded(child:_LibraryCard()),
            const SizedBox(width:12),
            Expanded(child:_ResumeCard()),
          ])),
        ])),
        const SizedBox(width:14),
        Expanded(flex:43, child: _DesktopCharacterPanel(
          character:character, portrait:_portrait, onChoose:_openCharacterPicker)),
      ])),
    ]),
  );

  Widget _mobileDashboard() => CustomScrollView(
    physics: const BouncingScrollPhysics(),
    slivers:[
      // The mobile reference begins directly with the weekday strip beneath
      // the system status area; unlike desktop, it has no branded top toolbar.
      SliverToBoxAdapter(child: Padding(
        padding: const EdgeInsets.fromLTRB(18,20,18,0),
        child:_WeekStrip())),
      SliverToBoxAdapter(child: Padding(
        padding: const EdgeInsets.fromLTRB(18,18,18,0),
        child:_ModeSelector())),
      SliverToBoxAdapter(child: Padding(
        padding: const EdgeInsets.fromLTRB(16,0,16,0),
        child: Column(children:[
          const SizedBox(height:10),
          const Text('183', style:TextStyle(fontSize:78,height:1.02,
            letterSpacing:-4,fontWeight:FontWeight.w500,color:ink)),
          const Text('Biblical characters to explore', style:TextStyle(
            fontSize:16,color:ink,fontWeight:FontWeight.w500)),
          const SizedBox(height:18),
          Row(children:[
            Expanded(child:_MobileMetricCard(icon:Icons.menu_book_rounded,
              title:'Books of the Bible',value:'66')),
            const SizedBox(width:10),
            Expanded(child:_MobileMetricCard(icon:Icons.auto_stories_rounded,
              title:'Avatar portraits',value:'${_characters.length}')),
          ]),
        ]),
      )),
      SliverToBoxAdapter(child: Padding(
        padding: const EdgeInsets.fromLTRB(18,24,18,10),
        child: const Text('Daily discoveries',style:TextStyle(
          fontSize:18,fontWeight:FontWeight.w700,color:ink)))),
      SliverToBoxAdapter(child: Padding(
        padding: const EdgeInsets.fromLTRB(16,0,16,0),
        child: Row(children:[
          Expanded(child:SizedBox(height:194,child:_DailyReadingCard())),
          const SizedBox(width:10),
          Expanded(child:SizedBox(height:194,child:_DailyCharacterCard(
            character:character,onTap:_openCharacterPicker))),
        ]),
      )),
      SliverToBoxAdapter(child: Padding(
        padding: const EdgeInsets.fromLTRB(16,12,16,108),
        child:SizedBox(height:128,child:_MobileBottomCard(character:character,
          onTap:_openCharacterPicker)))),
    ],
  );
}

class _TopBar extends StatelessWidget {
  final bool desktop; final VoidCallback onProfile;
  const _TopBar({required this.desktop,required this.onProfile});
  @override
  Widget build(BuildContext context) => Row(children:[
    ClipRRect(borderRadius:BorderRadius.circular(50),
      child:Image.asset('assets/brand/waynorth_compass_logo.png',
        width:desktop?34:31,height:desktop?34:31,fit:BoxFit.cover)),
    const SizedBox(width:8),
    const Text('WAY/NORTH',style:TextStyle(fontSize:12,
      fontWeight:FontWeight.w800,letterSpacing:1.2,color:ink)),
    const Spacer(),
    if (desktop) Container(width:220,height:34,
      padding:const EdgeInsets.symmetric(horizontal:12),
      decoration:BoxDecoration(color:white,borderRadius:BorderRadius.circular(20)),
      child:const Row(children:[Icon(Icons.search,size:15,color:grey),
        SizedBox(width:7),Text('Search Scripture',style:TextStyle(fontSize:10,color:grey))])),
    if (desktop) const SizedBox(width:10),
    _TopIcon(icon:Icons.notifications_none_rounded),
    const SizedBox(width:8),
    _TopIcon(icon:Icons.more_horiz_rounded),
    const SizedBox(width:8),
    GestureDetector(onTap:onProfile,child:const CircleAvatar(
      radius:15,backgroundColor:Color(0xFFE6E4E1),
      child:Icon(Icons.person_outline_rounded,size:17,color:ink))),
  ]);
}

class _TopIcon extends StatelessWidget {
  final IconData icon; const _TopIcon({required this.icon});
  @override
  Widget build(BuildContext context)=>Container(width:30,height:30,
    decoration:const BoxDecoration(color:white,shape:BoxShape.circle),
    child:Icon(icon,size:16,color:ink));
}

class _WeekStrip extends StatelessWidget {
  const _WeekStrip();
  @override
  Widget build(BuildContext context) {
    const days=[('Mon','10'),('Tue','11'),('Wed','12'),('Thu','13'),('Fri','14')];
    return Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,
      children:List.generate(days.length,(i){
        final selected=i==2;
        return Column(children:[
          Text(days[i].$1,style:TextStyle(fontSize:13,
            color:selected?ink:const Color(0xFF9A9A9A),
            fontWeight:selected?FontWeight.w700:FontWeight.w400)),
          const SizedBox(height:2),
          Text(days[i].$2,style:TextStyle(fontSize:selected?29:25,
            color:selected?ink:const Color(0xFF777777),
            fontWeight:selected?FontWeight.w500:FontWeight.w300)),
        ]);
      }));
  }
}

class _ModeSelector extends StatelessWidget {
  const _ModeSelector();
  @override
  Widget build(BuildContext context)=>Center(child:Container(
    padding:const EdgeInsets.all(4),
    decoration:BoxDecoration(color:const Color(0xFFEDEDEB),
      borderRadius:BorderRadius.circular(30)),
    child:Row(mainAxisSize:MainAxisSize.min,children:[
      const Padding(padding:EdgeInsets.symmetric(horizontal:15,vertical:8),
        child:Text('Reading',style:TextStyle(fontSize:13,color:grey))),
      Container(padding:const EdgeInsets.symmetric(horizontal:17,vertical:9),
        decoration:BoxDecoration(color:white,borderRadius:BorderRadius.circular(24),
          boxShadow:[BoxShadow(color:Colors.black.withOpacity(.04),blurRadius:8)]),
        child:const Text('Study',style:TextStyle(fontSize:13,
          color:ink,fontWeight:FontWeight.w700))),
    ]),
  ));
}

class _MobileMetricCard extends StatelessWidget {
  final IconData icon; final String title,value;
  const _MobileMetricCard({required this.icon,required this.title,required this.value});
  @override
  Widget build(BuildContext context)=>Container(
    height:130,padding:const EdgeInsets.all(14),
    decoration:BoxDecoration(color:white,borderRadius:BorderRadius.circular(25),
      boxShadow:[BoxShadow(color:Colors.black.withOpacity(.025),blurRadius:12)]),
    child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
      Icon(icon,size:23,color:const Color(0xFF555555)),
      const SizedBox(height:12),
      Text(title,style:const TextStyle(fontSize:12,color:grey)),
      const SizedBox(height:3),
      Text(value,style:const TextStyle(fontSize:20,fontWeight:FontWeight.w700,color:ink)),
    ]),
  );
}

class _DailyReadingCard extends StatelessWidget {
  @override
  Widget build(BuildContext context)=>_SoftCard(child:Column(
    crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Row(children:[Text('Reading',style:TextStyle(fontSize:14,
        fontWeight:FontWeight.w700,color:ink)),Spacer(),
        Text('—',style:TextStyle(fontSize:12,color:grey))]),
      const SizedBox(height:7),
      const Row(children:[Icon(Icons.circle,size:7,color:green),
        SizedBox(width:5),Expanded(child:Text('Ready when you are',
          maxLines:1,overflow:TextOverflow.ellipsis,
          style:TextStyle(fontSize:10,color:grey)))]),
      const SizedBox(height:5),
      const Text('Begin today',style:TextStyle(fontSize:24,
        letterSpacing:-1,fontWeight:FontWeight.w500,color:ink)),
      const Spacer(),
      SizedBox(height:45,child:CustomPaint(
        painter:MiniBarPainter(values:[.25,.48,.34,.72,.42,.6,.35,.8,.54,.7]),
        child:const SizedBox.expand())),
    ],
  ));
}

class _DailyCharacterCard extends StatelessWidget {
  final BiblicalCharacter? character; final VoidCallback onTap;
  const _DailyCharacterCard({required this.character,required this.onTap});
  @override
  Widget build(BuildContext context)=>InkWell(onTap:onTap,borderRadius:BorderRadius.circular(25),
    child:_SoftCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Text('Character focus',style:TextStyle(fontSize:14,
        fontWeight:FontWeight.w700,color:ink)),
      const SizedBox(height:8),
      Expanded(child:Row(children:[
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,
          mainAxisAlignment:MainAxisAlignment.center,children:[
            Text(character?.name??'Adam',maxLines:1,
              overflow:TextOverflow.ellipsis,
              style:const TextStyle(fontSize:18,
                fontWeight:FontWeight.w700,color:ink)),
            const SizedBox(height:2),
            Text(character?.role??'First man',maxLines:1,
              overflow:TextOverflow.ellipsis,
              style:const TextStyle(fontSize:10,color:grey)),
            const SizedBox(height:4),
            const Text('Change  ↗',style:TextStyle(fontSize:10,
              color:coral,fontWeight:FontWeight.w700)),
          ])),
        if(character!=null)Expanded(child:Image.asset('$avatarRoot${character!.path}',
          fit:BoxFit.contain,errorBuilder:(_,__,___)=>const Icon(Icons.person,color:grey))),
      ])),
    ])));
}

class _MobileBottomCard extends StatelessWidget {
  final BiblicalCharacter? character; final VoidCallback onTap;
  const _MobileBottomCard({required this.character,required this.onTap});
  @override
  Widget build(BuildContext context)=>InkWell(onTap:onTap,borderRadius:BorderRadius.circular(24),
    child:Container(padding:const EdgeInsets.all(17),
      decoration:BoxDecoration(color:white,borderRadius:BorderRadius.circular(24)),
      child:Row(children:[
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,
          mainAxisAlignment:MainAxisAlignment.center,children:[
            const Text('YOUR COMPANION',style:TextStyle(fontSize:9,
              letterSpacing:1.4,fontWeight:FontWeight.w700,color:grey)),
            const SizedBox(height:5),
            Text(character?.name??'Choose a character',style:const TextStyle(
              fontSize:18,fontWeight:FontWeight.w700,color:ink)),
            Text(character?.ageLine??'Explore the biblical character collection',
              maxLines:2,style:const TextStyle(fontSize:10,color:grey)),
          ])),
        const Icon(Icons.arrow_forward_rounded,color:coral,size:21),
      ]),
    ));
}

class _SoftCard extends StatelessWidget {
  final Widget child; const _SoftCard({required this.child});
  @override
  Widget build(BuildContext context)=>Container(
    padding:const EdgeInsets.all(15),
    decoration:BoxDecoration(color:white,borderRadius:BorderRadius.circular(25),
      boxShadow:[BoxShadow(color:Colors.black.withOpacity(.025),blurRadius:12)]),
    child:child);
}

class _DesktopCharacterPanel extends StatelessWidget {
  final BiblicalCharacter? character; final AnimationController portrait;
  final VoidCallback onChoose;
  const _DesktopCharacterPanel({required this.character,
    required this.portrait,required this.onChoose});
  @override
  Widget build(BuildContext context)=>Container(
    clipBehavior:Clip.antiAlias,
    decoration:BoxDecoration(color:white,borderRadius:BorderRadius.circular(24)),
    child:Stack(children:[
      Positioned(left:18,top:17,child:Column(crossAxisAlignment:CrossAxisAlignment.start,
        children:[
          const Text('YOUR BIBLICAL COMPANION',style:TextStyle(fontSize:9,
            letterSpacing:1.5,fontWeight:FontWeight.w700,color:grey)),
          const SizedBox(height:6),
          Text(character?.name??'Adam',style:const TextStyle(fontSize:25,
            fontWeight:FontWeight.w700,color:ink)),
          Text(character?.role??'The first man',style:const TextStyle(fontSize:10,color:grey)),
        ])),
      Positioned(right:5,top:12,child:IconButton(
        onPressed:onChoose,icon:const Icon(Icons.favorite_border,size:18,color:ink))),
      Positioned(right:0,top:58,bottom:108,width:250,
        child: AnimatedBuilder(animation:portrait,builder:(context,child)=>
          Transform.translate(offset:Offset(0,(1-portrait.value)*28),
            child:Opacity(opacity:portrait.value,child:child)),
          child:character==null?const SizedBox():Image.asset(
            '$avatarRoot${character!.path}',fit:BoxFit.contain,alignment:Alignment.bottomCenter,
            errorBuilder:(_,__,___)=>const Icon(Icons.person,size:140,color:grey)))),
      Positioned(left:18,right:18,bottom:16,child:Column(
        crossAxisAlignment:CrossAxisAlignment.start,children:[
          Row(children:[
            _Tag(character?.testament??'SCRIPTURE'),
            const SizedBox(width:6),
            _Tag(character?.age??''),
          ]),
          const SizedBox(height:9),
          Text(character?.ageLine??'Age details',style:const TextStyle(
            fontSize:10,color:grey,fontWeight:FontWeight.w600)),
          const SizedBox(height:8),
          Row(children:[
            Expanded(child:_InfoTile(label:'STORY',value:character?.name??'Adam',
              icon:Icons.auto_stories_outlined)),
            const SizedBox(width:8),
            Expanded(child:_InfoTile(label:'REFERENCE',value:_referenceFor(character),
              icon:Icons.menu_book_outlined)),
          ]),
          const SizedBox(height:8),
          SizedBox(height:54,child:CustomPaint(
            painter:MiniLinePainter(),child:const SizedBox.expand())),
          Align(alignment:Alignment.centerRight,child:TextButton.icon(
            onPressed:onChoose,icon:const Icon(Icons.swap_horiz,size:15),
            label:const Text('Change character',style:TextStyle(fontSize:10)),
            style:TextButton.styleFrom(foregroundColor:coral))),
        ])),
    ]),
  );
  String _referenceFor(BiblicalCharacter? c) {
    if(c==null)return 'Genesis 1–5';
    const refs={'Adam':'Genesis 1–5','Eve':'Genesis 2–4','Noah':'Genesis 5–10',
      'Abraham':'Genesis 12–25','Moses':'Exodus–Deuteronomy','David':'1 Samuel 16 – 1 Kings 2',
      'Elijah':'1 Kings 17 – 2 Kings 2','Daniel':'Daniel 1–12','Esther':'Esther 1–10',
      'Ruth':'Ruth 1–4','Paul':'Acts 9–28','Peter':'The Gospels; Acts'};
    return refs[c.name]??'See character study';
  }
}

class _Tag extends StatelessWidget {
  final String text; const _Tag(this.text);
  @override
  Widget build(BuildContext context)=>Container(
    padding:const EdgeInsets.symmetric(horizontal:8,vertical:5),
    decoration:BoxDecoration(color:const Color(0xFFF3F3F1),
      borderRadius:BorderRadius.circular(12)),
    child:Text(text.toUpperCase(),style:const TextStyle(fontSize:8,
      letterSpacing:.5,fontWeight:FontWeight.w700,color:grey)));
}

class _InfoTile extends StatelessWidget {
  final String label,value; final IconData icon;
  const _InfoTile({required this.label,required this.value,required this.icon});
  @override
  Widget build(BuildContext context)=>Container(
    padding:const EdgeInsets.all(9),
    decoration:BoxDecoration(color:const Color(0xFFF6F6F4),
      borderRadius:BorderRadius.circular(12)),
    child:Row(children:[
      Icon(icon,size:15,color:grey),const SizedBox(width:7),
      Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(label,style:const TextStyle(fontSize:7,letterSpacing:1,
          fontWeight:FontWeight.w700,color:grey)),
        Text(value,maxLines:1,overflow:TextOverflow.ellipsis,
          style:const TextStyle(fontSize:10,fontWeight:FontWeight.w700,color:ink)),
      ])),
    ]));
}

class _StudyPulseCard extends StatelessWidget {
  @override
  Widget build(BuildContext context)=>Container(
    padding:const EdgeInsets.all(17),
    decoration:BoxDecoration(color:white,borderRadius:BorderRadius.circular(22)),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[
        const Text('TODAY’S STUDY',style:TextStyle(fontSize:9,
          letterSpacing:1.5,fontWeight:FontWeight.w700,color:grey)),
        const Spacer(),_smallCircle(Icons.more_horiz),
      ]),
      const SizedBox(height:10),
      Row(children:[
        _StudyStat(label:'PLAN',value:'Genesis 1–2'),
        const SizedBox(width:26),
        _StudyStat(label:'STATUS',value:'Ready to begin'),
        const Spacer(),
        const Text('01',style:TextStyle(fontSize:43,height:1,
          fontWeight:FontWeight.w700,letterSpacing:-2,color:ink)),
        const Text(' / 02',style:TextStyle(fontSize:10,color:grey)),
      ]),
      const Spacer(),
      Row(children:const [
        Icon(Icons.circle,size:6,color:coral),SizedBox(width:5),
        Text('Your reading pathway',style:TextStyle(fontSize:9,color:grey)),
        Spacer(),Text('GENESIS',style:TextStyle(fontSize:8,
          letterSpacing:1,fontWeight:FontWeight.w700,color:grey)),
      ]),
      const SizedBox(height:6),
      Expanded(child:CustomPaint(painter:DottedPulsePainter(),
        child:const SizedBox.expand())),
    ]),
  );
}

class _StudyStat extends StatelessWidget {
  final String label,value; const _StudyStat({required this.label,required this.value});
  @override
  Widget build(BuildContext context)=>Column(crossAxisAlignment:CrossAxisAlignment.start,
    children:[
      Text(label,style:const TextStyle(fontSize:8,letterSpacing:1,
        fontWeight:FontWeight.w700,color:grey)),
      const SizedBox(height:4),
      Text(value,style:const TextStyle(fontSize:12,fontWeight:FontWeight.w600,color:ink)),
    ]);
}

class _LibraryCard extends StatelessWidget {
  @override
  Widget build(BuildContext context)=>Container(padding:const EdgeInsets.all(15),
    decoration:BoxDecoration(color:white,borderRadius:BorderRadius.circular(20)),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[const Text('YOUR LIBRARY',style:TextStyle(fontSize:8,
        letterSpacing:1.4,fontWeight:FontWeight.w700,color:grey)),const Spacer(),
        _smallCircle(Icons.north_east)]),
      const Spacer(),
      const Icon(Icons.menu_book_rounded,size:23,color:coral),
      const SizedBox(height:8),
      const Text('Explore Scripture',style:TextStyle(fontSize:15,
        fontWeight:FontWeight.w700,color:ink)),
      const SizedBox(height:4),
      const Text('Books, people, places and themes.',style:TextStyle(fontSize:9,color:grey)),
    ]));
}

class _ResumeCard extends StatelessWidget {
  @override
  Widget build(BuildContext context)=>Container(padding:const EdgeInsets.all(15),
    decoration:BoxDecoration(color:white,borderRadius:BorderRadius.circular(20)),
    child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Text('CONTINUE EXPLORING',style:TextStyle(fontSize:8,
        letterSpacing:1.2,fontWeight:FontWeight.w700,color:grey)),
      const Spacer(),
      const Text('The story of Adam',style:TextStyle(fontSize:15,
        fontWeight:FontWeight.w700,color:ink)),
      const SizedBox(height:4),
      const Text('Creation · The garden · The fall',style:TextStyle(fontSize:9,color:grey)),
      const Spacer(),
      const Text('Open character study  →',style:TextStyle(fontSize:9,
        color:coral,fontWeight:FontWeight.w700)),
    ]));
}

Widget _smallCircle(IconData icon)=>Container(width:25,height:25,
  decoration:const BoxDecoration(color:Color(0xFFF5F5F3),shape:BoxShape.circle),
  child:Icon(icon,size:13,color:grey));

class _NavigationDeck extends StatelessWidget {
  final bool desktop; final int selected; final AnimationController roll;
  final ValueChanged<int> onTap;
  const _NavigationDeck({required this.desktop,required this.selected,
    required this.roll,required this.onTap});
  @override
  Widget build(BuildContext context) {
    final entries=desktop
      ? const [(Icons.calendar_month_outlined,'Journey'),
        (Icons.menu_book_outlined,'Bible'),(Icons.home_rounded,'Home'),
        (Icons.people_alt_outlined,'People'),(Icons.person_outline_rounded,'Profile')]
      : const [(Icons.calendar_month_outlined,'Journey'),
        (Icons.home_rounded,'Home'),(Icons.person_outline_rounded,'Profile')];
    return AnimatedBuilder(animation:roll,builder:(context,child){
      final t=math.sin(roll.value*math.pi);
      return Transform(
        alignment:Alignment.center,
        transform:Matrix4.identity()..setEntry(3,2,.0015)
          ..rotateX(t*.09)..rotateZ(t*.012),
        child:Container(
          padding:EdgeInsets.symmetric(horizontal:desktop?13:10,vertical:8),
          decoration:BoxDecoration(color:white.withOpacity(.97),
            borderRadius:BorderRadius.circular(40),
            boxShadow:[BoxShadow(color:Colors.black.withOpacity(.18),
              blurRadius:28,offset:const Offset(0,10))]),
          child:Row(mainAxisSize:MainAxisSize.min,children:List.generate(entries.length,(i){
            final active=i==selected;
            final offset=active?math.sin(roll.value*math.pi*2)*-5:0.0;
            return GestureDetector(onTap:()=>onTap(i),child:AnimatedContainer(
              duration:const Duration(milliseconds:420),curve:Curves.easeOutBack,
              width:desktop?48:49,height:desktop?48:49,
              margin:EdgeInsets.symmetric(horizontal:desktop?3:5),
              transform:Matrix4.translationValues(0,active?offset:0,0),
              decoration:BoxDecoration(color:active?coral:Colors.transparent,
                shape:BoxShape.circle),
              child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
                Icon(entries[i].$1,size:active?22:20,
                  color:active?white:const Color(0xFF444444)),
                if(desktop&&active) const SizedBox(height:1),
                if(desktop&&active) const Text('Home',style:TextStyle(
                  fontSize:6,color:white,fontWeight:FontWeight.w700)),
              ]),
            ));
          })),
        ),
      );
    });
  }
}

class MiniBarPainter extends CustomPainter {
  final List<double> values; MiniBarPainter({required this.values});
  @override
  void paint(Canvas canvas,Size size){
    final p=Paint()..color=coral.withOpacity(.85)..strokeCap=StrokeCap.round..strokeWidth=5;
    final step=size.width/(values.length+1);
    for(var i=0;i<values.length;i++){
      final x=step*(i+1), h=values[i]*size.height;
      canvas.drawLine(Offset(x,size.height),Offset(x,size.height-h),p);
      canvas.drawCircle(Offset(x,size.height-h),2.8,p);
    }
  }
  @override bool shouldRepaint(covariant MiniBarPainter old)=>false;
}

class MiniLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas,Size size){
    final p=Paint()..color=coral.withOpacity(.85)..style=PaintingStyle.stroke
      ..strokeWidth=2.1..strokeCap=StrokeCap.round..strokeJoin=StrokeJoin.round;
    final path=Path();
    const vals=[.58,.56,.6,.54,.62,.34,.72,.82,.58,.62,.49,.55,.53,.59,.57,.45,.65,.27,.9,.72,.57,.6,.54];
    for(var i=0;i<vals.length;i++){
      final x=i/(vals.length-1)*size.width;
      final y=size.height*(1-vals[i]);
      if(i==0)path.moveTo(x,y);else path.lineTo(x,y);
    }
    canvas.drawPath(path,p);
  }
  @override bool shouldRepaint(covariant MiniLinePainter old)=>false;
}

class DottedPulsePainter extends CustomPainter {
  @override
  void paint(Canvas canvas,Size size){
    final p=Paint()..color=coral.withOpacity(.8)..style=PaintingStyle.fill;
    const n=64;
    for(var i=0;i<n;i++){
      final x=i/(n-1)*size.width;
      final wave=(math.sin(i*.49)*.22+math.sin(i*.17)*.18+math.cos(i*.91)*.10).abs();
      final height=.16+wave;
      for(var j=0;j<5;j++){
        final y=size.height-(j+1)*(size.height/6);
        if(j/5<height)canvas.drawCircle(Offset(x,y),1.6,p);
      }
    }
  }
  @override bool shouldRepaint(covariant DottedPulsePainter old)=>false;
}
