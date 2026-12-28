import 'package:flutter/material.dart';

import 'daily_scripture_composition_engine.dart';
import 'desktop_scripture_motion.dart';

/// Full-bleed Scripture artwork renderer. Each composition family changes its
/// spatial hierarchy and decorative grammar, not merely its typeface.
class ScriptureEditorialArtwork extends StatelessWidget {
  const ScriptureEditorialArtwork({
    super.key,
    required this.imageAsset,
    required this.scripture,
    required this.reference,
    required this.plan,
    this.imageAlignment = Alignment.center,
    this.showEditionMark = true,
  });

  final String imageAsset, scripture, reference;
  final ScriptureCompositionPlan plan;
  final Alignment imageAlignment;
  final bool showEditionMark;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final w = constraints.maxWidth;
      final h = constraints.maxHeight;
      final compact = w < 360;
      final c = plan.composition;
      final color = c.family == ScriptureCompositionFamily.literary
          ? const Color(0xFF29251F)
          : (plan.isLightText ? Colors.white : const Color(0xFF17201E));
      final accent = plan.isLightText ? const Color(0xFFE9B8A4) : const Color(0xFFB85F4C);
      final horizontal = (w * .075).clamp(20.0, 48.0).toDouble();
      final top = (h * .085).clamp(28.0, 76.0).toDouble();
      final text = _scriptureText(scripture, color, accent, compact);
      final alignment = _alignment(plan.region);
      final isTop = plan.region.name.startsWith('upper');
      final isBottom = plan.region.name.startsWith('lower');
      final left = plan.region.name.endsWith('Left');
      final right = plan.region.name.endsWith('Right');
      final x = left ? horizontal : (right ? horizontal : horizontal * .7);
      final y = isTop ? top : (isBottom ? h * .53 : h * .32);
      final maxWidth = (w * c.maxWidthFraction).clamp(180.0, w - horizontal * 2).toDouble();
      final content = _compositionBody(c.family, scripture, text, color, accent, maxWidth, compact);

      return ClipRect(
        child: Stack(fit: StackFit.expand, children: [
          Image.asset(imageAsset, fit: BoxFit.cover, alignment: imageAlignment),
          DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: plan.isLightText
                ? [Colors.black.withOpacity(plan.scrimOpacity * .55), Colors.transparent, Colors.black.withOpacity(plan.scrimOpacity + .12)]
                : [Colors.white.withOpacity(.18), Colors.transparent, Colors.white.withOpacity(.28)],
            stops: const [0, .48, 1],
          ))),
          if (c.family == ScriptureCompositionFamily.cinematic)
            DecoratedBox(decoration: BoxDecoration(color: Colors.black.withOpacity(.12))),
          if (c.family == ScriptureCompositionFamily.swissGrid) _gridOverlay(color),
          if (c.family == ScriptureCompositionFamily.magazineCover) _coverMasthead(color, accent, horizontal, top),
          if (c.family == ScriptureCompositionFamily.layered) _layerEcho(scripture, color, horizontal, h),
          if (c.family == ScriptureCompositionFamily.vertical) _verticalRail(color, accent, horizontal, h),
          if (c.family == ScriptureCompositionFamily.experimental) _experimentalMarker(accent, horizontal, top),
          if (c.family == ScriptureCompositionFamily.minimal) _minimalRule(color, horizontal, h),
          Positioned(left: right ? null : x, right: right ? horizontal : null, top: y,
            width: maxWidth,
            child: DesktopScriptureReveal(
              motion: plan.motion,
              scale: plan.motion == 'scale-fade' || plan.motion == 'dropcap-expand' || plan.motion == 'letterform-reveal',
              child: Align(alignment: alignment, child: ConstrainedBox(constraints: BoxConstraints(maxHeight: plan.textHeight), child: content)),
            )),
          Positioned(left: horizontal, right: horizontal, bottom: (h * .065).clamp(22.0, 54.0).toDouble(),
            child: DesktopScriptureReveal(
              motion: plan.motion == 'none' ? 'none' : 'reference-reveal',
              child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Expanded(child: _reference(color, accent)),
                if (showEditionMark) Text('WAY / NORTH', style: TextStyle(color: color.withOpacity(.78), fontSize: 9, letterSpacing: 2.4, fontWeight: FontWeight.w700)),
              ]),
            )),
          if (c.family == ScriptureCompositionFamily.dropCap)
            Positioned(left: horizontal, top: top * .55, child: Text('“', style: TextStyle(fontFamily: 'PlayfairDisplay', fontSize: 72, height: 1, color: accent.withOpacity(.82)))),
        ]),
      );
    });
  }

  Widget _compositionBody(ScriptureCompositionFamily family, String raw, Widget text, Color color, Color accent, double width, bool compact) {
    switch (family) {
      case ScriptureCompositionFamily.monumental:
        return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Container(width: 38, height: 3, color: accent), const SizedBox(height: 18),
          text,
        ]);
      case ScriptureCompositionFamily.poetic:
        return Padding(padding: const EdgeInsets.only(left: 18), child: Container(decoration: BoxDecoration(border: Border(left: BorderSide(color: accent, width: 1.5))), padding: const EdgeInsets.only(left: 18), child: text));
      case ScriptureCompositionFamily.contemporary:
        return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text('A WORD FOR TODAY', style: TextStyle(color: accent, fontSize: 9, letterSpacing: 2.2, fontWeight: FontWeight.w800)),
          const SizedBox(height: 13), text,
        ]);
      case ScriptureCompositionFamily.cinematic:
        return Column(mainAxisSize: MainAxisSize.min, children: [text, const SizedBox(height: 20), Container(width: 30, height: 1, color: accent)]);
      case ScriptureCompositionFamily.minimal:
        return Column(mainAxisSize: MainAxisSize.min, children: [text, const SizedBox(height: 20), Container(width: 26, height: 1, color: color.withOpacity(.8))]);
      case ScriptureCompositionFamily.experimental:
        return Transform.translate(offset: const Offset(10, -4), child: Container(padding: const EdgeInsets.fromLTRB(16, 14, 12, 16), decoration: BoxDecoration(border: Border(left: BorderSide(color: accent, width: 3)), color: Colors.black.withOpacity(.10)), child: text));
      case ScriptureCompositionFamily.kinetic:
        return Transform.rotate(angle: -.025, child: Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12), color: accent.withOpacity(.15), child: text));
      case ScriptureCompositionFamily.typographicArt:
        return Stack(alignment: Alignment.center, children: [
          Text(_firstWord(raw).toUpperCase(), maxLines: 1, overflow: TextOverflow.clip, style: TextStyle(fontFamily: 'Oswald', fontSize: compact ? 54 : 92, fontWeight: FontWeight.w900, color: accent.withOpacity(.22), letterSpacing: -4)),
          Padding(padding: const EdgeInsets.all(8), child: text),
        ]);
      case ScriptureCompositionFamily.literary:
        return Container(padding: const EdgeInsets.fromLTRB(20, 24, 18, 22), decoration: BoxDecoration(color: const Color(0xFFF4EBDD).withOpacity(.91), border: Border.all(color: const Color(0xFFB8A78C).withOpacity(.8))), child: DefaultTextStyle.merge(style: const TextStyle(color: Color(0xFF29251F)), child: text));
      case ScriptureCompositionFamily.magazineCover:
        return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [Container(width: 44, height: 3, color: accent), const SizedBox(height: 12), text, const SizedBox(height: 14), Text('THE DAILY EDITION  ·  SCRIPTURE', style: TextStyle(color: color.withOpacity(.8), fontSize: 8, letterSpacing: 1.6, fontWeight: FontWeight.w700))]);
      case ScriptureCompositionFamily.dropCap:
        return _dropCapText(raw, color, accent, compact);
      case ScriptureCompositionFamily.splitLayout:
        final words = raw.split(RegExp(r'\s+'));
        final split = (words.length / 2).ceil().clamp(1, words.length).toInt();
        final first = words.take(split).join(' ');
        final second = words.skip(split).join(' ');
        return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [Text(first, style: TextStyle(fontFamily: 'Manrope', fontSize: compact ? 22 : 30, height: 1.18, fontWeight: FontWeight.w700, color: color)), if(second.isNotEmpty) Padding(padding: const EdgeInsets.only(left: 26, top: 18), child: Text(second, style: TextStyle(fontFamily: 'PlayfairDisplay', fontSize: compact ? 19 : 25, height: 1.28, color: color.withOpacity(.94), fontStyle: FontStyle.italic)))]);
      case ScriptureCompositionFamily.handwrittenAccent:
        return Stack(clipBehavior: Clip.none, children: [Positioned(left: 0, bottom: -16, child: Transform.rotate(angle: -.04, child: Text('remember', style: TextStyle(fontFamily: 'Caveat', fontSize: compact ? 32 : 42, color: accent.withOpacity(.9))))), Padding(padding: const EdgeInsets.only(bottom: 26), child: text)]);
      case ScriptureCompositionFamily.vertical:
        return Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Container(width: 3, color: accent, margin: const EdgeInsets.only(right: 13)), Flexible(child: text)]);
      case ScriptureCompositionFamily.layered:
        return Container(padding: const EdgeInsets.all(17), decoration: BoxDecoration(border: Border.all(color: color.withOpacity(.62), width: 1), color: Colors.black.withOpacity(.08)), child: text);
      case ScriptureCompositionFamily.swissGrid:
        return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [Row(children: [Container(width: 20, height: 2, color: accent), const SizedBox(width: 8), Text('SCRIPTURE / DAILY', style: TextStyle(color: color.withOpacity(.85), fontSize: 8, letterSpacing: 1.8, fontWeight: FontWeight.w800))]), const SizedBox(height: 16), text]);
    }
  }

  Widget _scriptureText(String text, Color color, Color accent, bool compact) {
    final spans=<TextSpan>[];
    final emphasis=<int>{};
    for(final range in plan.emphasisRanges){emphasis.add(range[0]);emphasis.add(range[1]);}
    final breaks=plan.lineBreaks.toSet();
    var cursor=0;
    while(cursor<text.length){
      if(breaks.contains(cursor)){spans.add(const TextSpan(text:'\n'));}
      final emphasized=plan.emphasisRanges.any((r)=>cursor>=r[0]&&cursor<r[1]);
      var end=cursor+1;
      while(end<text.length && !breaks.contains(end) && !emphasis.contains(end) && plan.emphasisRanges.any((r)=>end>=r[0]&&end<r[1])==emphasized){end++;}
      spans.add(TextSpan(text:text.substring(cursor,end),style:emphasized?TextStyle(color:accent,fontWeight:FontWeight.w800):null));
      cursor=end;
    }
    return RichText(text:TextSpan(style:TextStyle(fontFamily:plan.composition.fontFamily,fontSize:compact?plan.fontSize*.88:plan.fontSize,fontWeight:_weight(plan.composition.fontWeight),height:plan.composition.lineHeight,letterSpacing:plan.composition.letterSpacing,color:color,fontStyle:plan.composition.italic?FontStyle.italic:FontStyle.normal),children:spans),textAlign:_textAlign(plan.alignment),softWrap:true);
  }

  Widget _dropCapText(String raw,Color color,Color accent,bool compact){
    final first=raw.isEmpty?'':String.fromCharCode(raw.runes.first);
    final rest=raw.isEmpty?'':raw.substring(first.length);
    return RichText(text:TextSpan(children:[TextSpan(text:first,style:TextStyle(fontFamily:'PlayfairDisplay',fontSize:compact?62:82,height:.85,color:accent,fontWeight:FontWeight.w700)),TextSpan(text:rest,style:TextStyle(fontFamily:'PlayfairDisplay',fontSize:compact?22:30,height:1.3,color:color))]));
  }
  Widget _reference(Color color,Color accent)=>Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[Container(width:22,height:1,color:accent),const SizedBox(height:9),Text(reference,style:TextStyle(color:color,fontFamily:'Manrope',fontSize:12,fontWeight:FontWeight.w700,letterSpacing:.3))]);
  Widget _gridOverlay(Color color)=>Positioned.fill(child:IgnorePointer(child:CustomPaint(painter:_GridPainter(color.withOpacity(.18)))));
  Widget _coverMasthead(Color color,Color accent,double x,double y)=>Positioned(left:x,right:x,top:y*.45,child:Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[Text('WAY/NORTH',style:TextStyle(color:color,fontSize:10,letterSpacing:3,fontWeight:FontWeight.w900)),Container(width:26,height:2,color:accent)]));
  Widget _layerEcho(String text,Color color,double x,double h)=>Positioned(left:x,right:x,top:h*.19,child:Text(_firstWord(text).toUpperCase(),maxLines:1,overflow:TextOverflow.clip,style:TextStyle(fontFamily:'Oswald',fontSize:76,fontWeight:FontWeight.w900,letterSpacing:-3,color:color.withOpacity(.10))));
  Widget _verticalRail(Color color,Color accent,double x,double h)=>Positioned(right:x,top:h*.18,bottom:h*.18,child:Column(children:[Container(width:1,height:25,color:accent),const SizedBox(height:10),RotatedBox(quarterTurns:1,child:Text('WORD  ·  LIGHT  ·  LIFE',style:TextStyle(color:color.withOpacity(.8),fontSize:8,letterSpacing:2,fontWeight:FontWeight.w700))),const SizedBox(height:10),Container(width:1,height:25,color:accent)]));
  Widget _experimentalMarker(Color accent,double x,double y)=>Positioned(right:x,top:y-25,child:Text('✳',style:TextStyle(color:accent,fontSize:24)));
  Widget _minimalRule(Color color,double x,double h)=>Positioned(left:x,right:x,top:h*.2,child:Align(alignment:Alignment.center,child:Container(width:1,height:28,color:color.withOpacity(.65))));
  Alignment _alignment(ScriptureTextRegion region)=>switch(region){ScriptureTextRegion.upperLeft||ScriptureTextRegion.middleLeft||ScriptureTextRegion.lowerLeft=>Alignment.centerLeft,ScriptureTextRegion.upperRight||ScriptureTextRegion.middleRight||ScriptureTextRegion.lowerRight=>Alignment.centerRight,_=>Alignment.center};
  TextAlign _textAlign(ScriptureTextAlignment a)=>switch(a){ScriptureTextAlignment.center=>TextAlign.center,ScriptureTextAlignment.right=>TextAlign.right,ScriptureTextAlignment.justify=>TextAlign.justify,_=>TextAlign.left};
  FontWeight _weight(String w)=>switch(w){'400'=>FontWeight.w400,'500'=>FontWeight.w500,'600'=>FontWeight.w600,'700'=>FontWeight.w700,'800'=>FontWeight.w800,_=>FontWeight.w600};
  String _firstWord(String value){final words=value.trim().split(RegExp(r'\s+'));return words.isEmpty?'':words.first;}
}

class _GridPainter extends CustomPainter {
  _GridPainter(this.color); final Color color;
  @override void paint(Canvas canvas,Size size){final p=Paint()..color=color..strokeWidth=.7;for(var i=1;i<4;i++){final x=size.width*i/4;canvas.drawLine(Offset(x,0),Offset(x,size.height),p);}for(var i=1;i<5;i++){final y=size.height*i/5;canvas.drawLine(Offset(0,y),Offset(size.width,y),p);}}
  @override bool shouldRepaint(covariant _GridPainter old)=>old.color!=color;
}
