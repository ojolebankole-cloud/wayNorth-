import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'daily_scripture_photography_engine.dart';

enum ScriptureCompositionFamily {
  monumental, poetic, contemporary, swissGrid, cinematic, minimal,
  experimental, kinetic, typographicArt, literary, magazineCover, dropCap,
  splitLayout, handwrittenAccent, vertical, layered,
}

enum ScriptureTextAlignment { left, center, right, justify }
enum ScriptureTextRegion { upperLeft, upperCentre, upperRight, middleLeft, middleCentre, middleRight, lowerLeft, lowerCentre, lowerRight }

class ScriptureComposition {
  const ScriptureComposition({
    required this.id, required this.name, required this.family,
    required this.fontFamily, required this.fontWeight,
    required this.minFontSize, required this.maxFontSize,
    required this.letterSpacing, required this.lineHeight,
    required this.alignment, required this.region,
    required this.maxWidthFraction, required this.maxHeightFraction,
    required this.decoration, required this.referencePlacement,
    required this.colorMode, required this.motion,
    required this.preferredZones, required this.maxWords,
    this.italic = false, this.dropCap = false, this.split = false,
  });
  final String id, name, fontFamily, fontWeight, decoration, referencePlacement, colorMode, motion;
  final ScriptureCompositionFamily family;
  final double minFontSize, maxFontSize, letterSpacing, lineHeight, maxWidthFraction, maxHeightFraction;
  final ScriptureTextAlignment alignment;
  final ScriptureTextRegion region;
  final List<String> preferredZones;
  final int maxWords;
  final bool italic, dropCap, split;

  Map<String, dynamic> toJson() => {'id':id,'name':name,'family':family.name,'fontFamily':fontFamily,'fontWeight':fontWeight,'minFontSize':minFontSize,'maxFontSize':maxFontSize,'letterSpacing':letterSpacing,'lineHeight':lineHeight,'alignment':alignment.name,'region':region.name,'maxWidthFraction':maxWidthFraction,'maxHeightFraction':maxHeightFraction,'decoration':decoration,'referencePlacement':referencePlacement,'colorMode':colorMode,'motion':motion,'preferredZones':preferredZones,'maxWords':maxWords,'italic':italic,'dropCap':dropCap,'split':split};
}

/// The 16 composition families are layout systems, not font presets.
class ScriptureCompositionLibrary {
  static const List<ScriptureComposition> all = [
    ScriptureComposition(id:'01-monumental',name:'Monumental',family:ScriptureCompositionFamily.monumental,fontFamily:'Oswald',fontWeight:'700',minFontSize:34,maxFontSize:78,letterSpacing:-1.8,lineHeight:0.94,alignment:ScriptureTextAlignment.left,region:ScriptureTextRegion.middleLeft,maxWidthFraction:.88,maxHeightFraction:.72,decoration:'oversized-numberless-display',referencePlacement:'bottom-left',colorMode:'high-contrast',motion:'scale-fade',preferredZones:['left','upper-left','lower-centre'],maxWords:16),
    ScriptureComposition(id:'02-poetic',name:'Poetic',family:ScriptureCompositionFamily.poetic,fontFamily:'PlayfairDisplay',fontWeight:'500',minFontSize:24,maxFontSize:48,letterSpacing:.1,lineHeight:1.28,alignment:ScriptureTextAlignment.left,region:ScriptureTextRegion.middleLeft,maxWidthFraction:.78,maxHeightFraction:.76,decoration:'staggered-poem-lines',referencePlacement:'bottom-right',colorMode:'soft-contrast',motion:'line-rise',preferredZones:['left','upper-left','right'],maxWords:42,italic:true),
    ScriptureComposition(id:'03-contemporary',name:'Contemporary',family:ScriptureCompositionFamily.contemporary,fontFamily:'Manrope',fontWeight:'600',minFontSize:25,maxFontSize:54,letterSpacing:-.55,lineHeight:1.12,alignment:ScriptureTextAlignment.left,region:ScriptureTextRegion.lowerLeft,maxWidthFraction:.82,maxHeightFraction:.62,decoration:'editorial-rule-and-kicker',referencePlacement:'top-left',colorMode:'adaptive',motion:'word-reveal',preferredZones:['lower-left','left','lower-centre'],maxWords:38),
    ScriptureComposition(id:'04-swiss-grid',name:'Swiss Grid',family:ScriptureCompositionFamily.swissGrid,fontFamily:'DMSans',fontWeight:'700',minFontSize:23,maxFontSize:46,letterSpacing:-.65,lineHeight:1.08,alignment:ScriptureTextAlignment.left,region:ScriptureTextRegion.upperLeft,maxWidthFraction:.68,maxHeightFraction:.72,decoration:'grid-lines-index',referencePlacement:'bottom-left',colorMode:'monochrome',motion:'grid-reveal',preferredZones:['upper-left','left','upper-right'],maxWords:45),
    ScriptureComposition(id:'05-cinematic',name:'Cinematic',family:ScriptureCompositionFamily.cinematic,fontFamily:'PlayfairDisplay',fontWeight:'500',minFontSize:27,maxFontSize:58,letterSpacing:-.35,lineHeight:1.12,alignment:ScriptureTextAlignment.center,region:ScriptureTextRegion.lowerCentre,maxWidthFraction:.88,maxHeightFraction:.58,decoration:'cinema-caption-vignette',referencePlacement:'bottom-centre',colorMode:'light-on-dark',motion:'slow-drift-fade',preferredZones:['lower-centre','upper-centre','left'],maxWords:34),
    ScriptureComposition(id:'06-minimal',name:'Minimal',family:ScriptureCompositionFamily.minimal,fontFamily:'Manrope',fontWeight:'400',minFontSize:23,maxFontSize:43,letterSpacing:.15,lineHeight:1.34,alignment:ScriptureTextAlignment.center,region:ScriptureTextRegion.middleCentre,maxWidthFraction:.72,maxHeightFraction:.64,decoration:'single-fine-rule',referencePlacement:'bottom-centre',colorMode:'quiet',motion:'gentle-fade',preferredZones:['upper-centre','lower-centre','left','right'],maxWords:32),
    ScriptureComposition(id:'07-experimental',name:'Experimental',family:ScriptureCompositionFamily.experimental,fontFamily:'SpaceGrotesk',fontWeight:'700',minFontSize:24,maxFontSize:52,letterSpacing:-1,lineHeight:1.02,alignment:ScriptureTextAlignment.left,region:ScriptureTextRegion.upperRight,maxWidthFraction:.74,maxHeightFraction:.78,decoration:'offset-blocks',referencePlacement:'bottom-left',colorMode:'accent-punctuation',motion:'directional-mask',preferredZones:['right','upper-right','lower-right'],maxWords:30),
    ScriptureComposition(id:'08-kinetic',name:'Kinetic',family:ScriptureCompositionFamily.kinetic,fontFamily:'SmoochSans',fontWeight:'700',minFontSize:30,maxFontSize:66,letterSpacing:-.7,lineHeight:1.0,alignment:ScriptureTextAlignment.left,region:ScriptureTextRegion.middleLeft,maxWidthFraction:.86,maxHeightFraction:.72,decoration:'staggered-word-bands',referencePlacement:'bottom-right',colorMode:'high-contrast',motion:'staggered-words',preferredZones:['left','upper-left','lower-left'],maxWords:24),
    ScriptureComposition(id:'09-typographic-art',name:'Typographic Art',family:ScriptureCompositionFamily.typographicArt,fontFamily:'Oswald',fontWeight:'700',minFontSize:28,maxFontSize:64,letterSpacing:-1.3,lineHeight:.96,alignment:ScriptureTextAlignment.center,region:ScriptureTextRegion.middleCentre,maxWidthFraction:.9,maxHeightFraction:.82,decoration:'letterform-echo',referencePlacement:'bottom-centre',colorMode:'duotone',motion:'letterform-reveal',preferredZones:['upper-centre','lower-centre','left','right'],maxWords:20),
    ScriptureComposition(id:'10-literary',name:'Literary',family:ScriptureCompositionFamily.literary,fontFamily:'PlayfairDisplay',fontWeight:'400',minFontSize:21,maxFontSize:39,letterSpacing:0,lineHeight:1.42,alignment:ScriptureTextAlignment.left,region:ScriptureTextRegion.middleLeft,maxWidthFraction:.76,maxHeightFraction:.82,decoration:'book-column-folio',referencePlacement:'bottom-left',colorMode:'warm-paper',motion:'page-unfold',preferredZones:['left','upper-left','right'],maxWords:70,italic:true),
    ScriptureComposition(id:'11-magazine-cover',name:'Magazine Cover',family:ScriptureCompositionFamily.magazineCover,fontFamily:'SpaceGrotesk',fontWeight:'700',minFontSize:27,maxFontSize:60,letterSpacing:-1.1,lineHeight:1.0,alignment:ScriptureTextAlignment.left,region:ScriptureTextRegion.lowerLeft,maxWidthFraction:.84,maxHeightFraction:.7,decoration:'masthead-cover-lines',referencePlacement:'top-right',colorMode:'editorial-accent',motion:'cover-slide',preferredZones:['lower-left','left','lower-centre'],maxWords:28),
    ScriptureComposition(id:'12-drop-cap',name:'Drop Cap',family:ScriptureCompositionFamily.dropCap,fontFamily:'PlayfairDisplay',fontWeight:'600',minFontSize:23,maxFontSize:42,letterSpacing:0,lineHeight:1.3,alignment:ScriptureTextAlignment.left,region:ScriptureTextRegion.middleLeft,maxWidthFraction:.82,maxHeightFraction:.78,decoration:'oversized-opening-glyph',referencePlacement:'bottom-right',colorMode:'classic',motion:'dropcap-expand',preferredZones:['left','upper-left','lower-left'],maxWords:56,dropCap:true),
    ScriptureComposition(id:'13-split-layout',name:'Split Layout',family:ScriptureCompositionFamily.splitLayout,fontFamily:'Manrope',fontWeight:'600',minFontSize:22,maxFontSize:43,letterSpacing:-.4,lineHeight:1.18,alignment:ScriptureTextAlignment.left,region:ScriptureTextRegion.middleLeft,maxWidthFraction:.9,maxHeightFraction:.72,decoration:'two-region-sequence',referencePlacement:'bottom-right',colorMode:'balanced',motion:'split-reveal',preferredZones:['left','right','upper-centre','lower-centre'],maxWords:40,split:true),
    ScriptureComposition(id:'14-handwritten-accent',name:'Handwritten Accent',family:ScriptureCompositionFamily.handwrittenAccent,fontFamily:'Manrope',fontWeight:'500',minFontSize:23,maxFontSize:44,letterSpacing:-.2,lineHeight:1.22,alignment:ScriptureTextAlignment.left,region:ScriptureTextRegion.lowerLeft,maxWidthFraction:.8,maxHeightFraction:.72,decoration:'script-accent-underlay',referencePlacement:'bottom-right',colorMode:'warm-accent',motion:'ink-write',preferredZones:['lower-left','left','upper-left'],maxWords:38),
    ScriptureComposition(id:'15-vertical',name:'Vertical',family:ScriptureCompositionFamily.vertical,fontFamily:'Oswald',fontWeight:'600',minFontSize:23,maxFontSize:48,letterSpacing:1.2,lineHeight:1.08,alignment:ScriptureTextAlignment.left,region:ScriptureTextRegion.middleRight,maxWidthFraction:.68,maxHeightFraction:.82,decoration:'vertical-side-rail',referencePlacement:'bottom-left',colorMode:'high-contrast',motion:'vertical-reveal',preferredZones:['right','upper-right','lower-right'],maxWords:26),
    ScriptureComposition(id:'16-layered',name:'Layered',family:ScriptureCompositionFamily.layered,fontFamily:'SpaceGrotesk',fontWeight:'600',minFontSize:24,maxFontSize:48,letterSpacing:-.6,lineHeight:1.12,alignment:ScriptureTextAlignment.center,region:ScriptureTextRegion.middleCentre,maxWidthFraction:.84,maxHeightFraction:.74,decoration:'controlled-outline-echo',referencePlacement:'bottom-centre',colorMode:'layered-contrast',motion:'depth-parallax',preferredZones:['upper-centre','lower-centre','left','right'],maxWords:34),
  ];

  static ScriptureComposition byId(String id) => all.firstWhere((item) => item.id == id);
}

class ScriptureCompositionAssignment {
  const ScriptureCompositionAssignment({required this.day,required this.verseId,required this.compositionId});
  final String day, verseId, compositionId;
  Map<String,dynamic> toJson()=>{'day':day,'verseId':verseId,'compositionId':compositionId};
  factory ScriptureCompositionAssignment.fromJson(Map<String,dynamic> j)=>ScriptureCompositionAssignment(day:j['day'] as String,verseId:j['verseId'] as String,compositionId:j['compositionId'] as String);
}

class ScriptureCompositionRequest {
  const ScriptureCompositionRequest({required this.day,required this.verseId,required this.text,required this.photo, this.preferredFamily, this.availableWidth=390, this.availableHeight=780, this.reducedMotion=false});
  final String day, verseId, text;
  final ScripturePhoto photo;
  final ScriptureCompositionFamily? preferredFamily;
  final double availableWidth, availableHeight;
  final bool reducedMotion;
  int get wordCount => RegExp(r"\b[\w’'-]+\b").allMatches(text).length;
  int get sentenceCount => RegExp(r'[.!?;:](?:\s|$)').allMatches(text).length.clamp(1, 8).toInt();
  bool get poetic => text.contains(';') || text.contains('\n') || sentenceCount >= 3;
}

class ScriptureCompositionPlan {
  const ScriptureCompositionPlan({required this.composition,required this.fontSize,required this.alignment,required this.region,required this.lineBreaks,required this.textWidth,required this.textHeight,required this.referencePlacement,required this.motion,required this.decoration,required this.emphasisRanges,required this.dropCap,required this.splitAtWord,required this.isLightText,required this.scrimOpacity});
  final ScriptureComposition composition;
  final double fontSize, textWidth, textHeight, scrimOpacity;
  final ScriptureTextAlignment alignment;
  final ScriptureTextRegion region;
  final List<int> lineBreaks;
  final String referencePlacement, motion, decoration;
  final List<List<int>> emphasisRanges;
  final String? dropCap;
  final int? splitAtWord;
  final bool isLightText;
  /// Returns text with only layout line breaks inserted. Removing newlines
  /// and joining whitespace reconstructs the original Scripture wording.
  String applyLineBreaks(String original) {
    final buffer = StringBuffer();
    var cursor = 0;
    for (final offset in lineBreaks) {
      if (offset <= cursor || offset >= original.length) continue;
      buffer.write(original.substring(cursor, offset));
      buffer.write('\n');
      cursor = offset;
    }
    buffer.write(original.substring(cursor));
    return buffer.toString().replaceAll(
      RegExp(r'[ \\t]*\\n[ \\t]*'),
      '\\n',
    );
  }
}

/// Stable, suitability-scored editorial selector plus responsive layout planner.
class DailyScriptureCompositionEngine {
  DailyScriptureCompositionEngine({SharedPreferences? preferences}) : _preferences=preferences;
  static const _key='waynorth.daily_scripture.compositions.v1';
  SharedPreferences? _preferences;
  final Map<String,ScriptureCompositionAssignment> _assignments={};
  List<ScriptureCompositionAssignment> get assignments=>List.unmodifiable(_assignments.values);

  Future<void> initialize() async {
    _preferences ??= await SharedPreferences.getInstance();
    final raw=_preferences!.getString(_key); if(raw==null)return;
    try { for(final item in (jsonDecode(raw) as List)){ final a=ScriptureCompositionAssignment.fromJson(Map<String,dynamic>.from(item as Map)); if(ScriptureCompositionLibrary.all.any((c)=>c.id==a.compositionId)) _assignments['${a.day}::${a.verseId}']=a; } } catch (_) { _assignments.clear(); }
  }

  Future<ScriptureCompositionPlan> compose(ScriptureCompositionRequest request) async {
    if(_preferences==null) await initialize();
    final key='${request.day}::${request.verseId}';
    final saved=_assignments[key];
    final recent=_assignments.values.where((a)=>a.day!=request.day).toList().reversed.take(7).map((a)=>a.compositionId).toSet();
    final candidates=ScriptureCompositionLibrary.all.map((c)=>_ScoredComposition(c,_score(c,request,recent))).toList()..sort((a,b)=>b.score.compareTo(a.score));
    final composition=saved!=null?ScriptureCompositionLibrary.byId(saved.compositionId):_choose(candidates,key);
    if(saved==null){_assignments[key]=ScriptureCompositionAssignment(day:request.day,verseId:request.verseId,compositionId:composition.id);await _persist();}
    return _plan(composition,request);
  }

  double _score(ScriptureComposition c, ScriptureCompositionRequest r, Set<String> recent){
    var s=0.0; final words=r.wordCount;
    if(words<=12 && {ScriptureCompositionFamily.monumental,ScriptureCompositionFamily.typographicArt,ScriptureCompositionFamily.minimal}.contains(c.family))s+=4;
    if(words>12&&words<=30&&{ScriptureCompositionFamily.contemporary,ScriptureCompositionFamily.cinematic,ScriptureCompositionFamily.magazineCover,ScriptureCompositionFamily.kinetic}.contains(c.family))s+=2;
    if(words>30&&{ScriptureCompositionFamily.literary,ScriptureCompositionFamily.poetic,ScriptureCompositionFamily.dropCap,ScriptureCompositionFamily.swissGrid}.contains(c.family))s+=4;
    if(r.poetic&&{ScriptureCompositionFamily.poetic,ScriptureCompositionFamily.literary,ScriptureCompositionFamily.splitLayout}.contains(c.family))s+=2;
    if(words>c.maxWords)s-=((words-c.maxWords)/8).clamp(1,5).toDouble();
    if(r.photo.textZones.any(c.preferredZones.contains))s+=2.2;
    if(r.photo.negativeSpace.any(c.preferredZones.contains))s+=1.2;
    if(r.photo.visualDensity=='high'&&{ScriptureCompositionFamily.minimal,ScriptureCompositionFamily.literary,ScriptureCompositionFamily.swissGrid}.contains(c.family))s+=1.1;
    if(r.photo.brightness=='dark'&&c.colorMode.contains('light'))s+=.8;
    if(r.photo.brightness=='bright'&&c.colorMode=='warm-paper')s+=.3;
    if(r.availableWidth<360&&c.maxWidthFraction<.75)s-=.5;
    if(recent.contains(c.id))s-=2.5;
    if(r.preferredFamily==c.family)s+=5;
    return s;
  }
  ScriptureComposition _choose(List<_ScoredComposition> candidates,String key){
    final top=candidates.take(5).toList(); final max=top.first.score;
    final eligible=top.where((x)=>x.score>=max-1.6).toList();
    // Seeded ranking makes the selected composition stable even before cache write.
    eligible.sort((a,b)=>_hash('$key:${a.value.id}').compareTo(_hash('$key:${b.value.id}')));
    return eligible.first.value;
  }

  ScriptureCompositionPlan _plan(ScriptureComposition c,ScriptureCompositionRequest r){
    final length=r.text.runes.length; final words=r.wordCount;
    final width=(r.availableWidth*c.maxWidthFraction).clamp(190.0,r.availableWidth-36).toDouble();
    final height=(r.availableHeight*c.maxHeightFraction).clamp(150.0,r.availableHeight-80).toDouble();
    final density=(words/((width/9).clamp(18,70))).clamp(.55,2.4);
    final size=(c.maxFontSize-(density-1)*12-(length>190?5:0)).clamp(c.minFontSize,c.maxFontSize).toDouble();
    final region=_adaptRegion(c.region,r.photo);
    final light=r.photo.brightness=='dark'||r.photo.contrastTreatment.contains('light-text')||r.photo.contrastTreatment.contains('dark-scrim');
    final scrim = r.photo.brightness == 'bright' ? .30 : (r.photo.visualDensity == 'high' ? .24 : .12);
    final emphasis=_emphasis(r.text);
    final firstWord=RegExp(r"""^[\s"'“‘(]*([\w’'-]+)""").firstMatch(r.text)?.group(1);
    return ScriptureCompositionPlan(composition:c,fontSize:size,alignment:c.alignment,region:region,lineBreaks:_lineBreakOffsets(r.text,width,size),textWidth:width,textHeight:height,referencePlacement:c.referencePlacement,motion:r.reducedMotion?'none':c.motion,decoration:c.decoration,emphasisRanges:emphasis,dropCap:c.dropCap&&firstWord!=null?String.fromCharCode(firstWord.runes.first):null,splitAtWord:c.split?(words/2).ceil():null,isLightText:light,scrimOpacity:scrim);
  }
  ScriptureTextRegion _adaptRegion(ScriptureTextRegion preferred,ScripturePhoto photo){
    final map={ScriptureTextRegion.upperLeft:'upper-left',ScriptureTextRegion.upperCentre:'upper-centre',ScriptureTextRegion.upperRight:'upper-right',ScriptureTextRegion.middleLeft:'left',ScriptureTextRegion.middleCentre:'upper-centre',ScriptureTextRegion.middleRight:'right',ScriptureTextRegion.lowerLeft:'lower-left',ScriptureTextRegion.lowerCentre:'lower-centre',ScriptureTextRegion.lowerRight:'lower-right'};
    final zone=map[preferred]!; if(photo.textZones.contains(zone)||photo.negativeSpace.contains(zone))return preferred;
    for(final pair in map.entries){if(photo.textZones.contains(pair.value)||photo.negativeSpace.contains(pair.value))return pair.key;}
    return preferred;
  }
  List<List<int>> _emphasis(String text){
    final matches=RegExp(r'\b(shall|will|love|peace|faith|hope|fear|strength|Lord|God|Christ|trust|mercy|grace)\b',caseSensitive:false).allMatches(text).take(3);
    return matches.map((m)=>[m.start,m.end]).toList();
  }
  List<int> _lineBreakOffsets(String text,double width,double size){
    final capacity=(width/(size*.53)).floor().clamp(14,72);
    final breaks=<int>[]; var lineLength=0;
    for(final match in RegExp(r'\S+').allMatches(text)){
      final word=match.group(0)!;
      if(lineLength>0 && lineLength+1+word.length>capacity){breaks.add(match.start);lineLength=word.length;}
      else {lineLength+=(lineLength==0?0:1)+word.length;}
    }
    return breaks;
  }
  int _hash(String value){var h=0x811c9dc5;for(final u in value.codeUnits){h=((h^u)*0x01000193)&0x7fffffff;}return h;}
  Future<void> _persist()async=>_preferences!.setString(_key,jsonEncode(_assignments.values.map((a)=>a.toJson()).toList()));
}
class _ScoredComposition{const _ScoredComposition(this.value,this.score);final ScriptureComposition value;final double score;}
