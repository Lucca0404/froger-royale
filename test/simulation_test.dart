import 'package:flutter_test/flutter_test.dart';
import 'package:frogger_royale/main.dart';

Map<String, dynamic> twoPlayers() => initialState({
  's0': {'uid':'a','name':'A'}, 's1': {'uid':'b','name':'B'},
});

void main() {
  test('10 segundos seguros e 5 segundos de espinhos', () {
    expect(spikes(0),false); expect(spikes(9999),false);
    expect(spikes(10000),true); expect(spikes(14999),true);
    expect(spikes(15000),false); expect(spikes(25000),true);
  });
  test('dois sapos que acampam nas zonas morrem simultaneamente', () {
    final s=advance(twoPlayers(),{},9999);
    expect(s['winner'],'');
    final next=advance(s,{},10000);
    expect(next['winner'],'DRAW');
  });
  test('invasor toma a zona e expulsa o ocupante', () {
    final s=twoPlayers();
    final p=obj(s['players']);
    p['a']['x']=1; p['a']['y']=4;
    p['b']['x']=1; p['b']['y']=3;
    final next=advance(s,{'a':{'seq':1,'dx':0,'dy':-1}},100);
    final after=obj(next['players']);
    expect(after['a']['y'],3);
    expect(after['a']['alive'],true);
    expect(after['b']['y'],2);
    expect(after['b']['alive'],false);
    expect(next['winner'],'a');
  });
  test('movimento diagonal não é aceito', () {
    final next=advance(twoPlayers(),{'a':{'seq':1,'dx':1,'dy':-1}},100);
    expect(obj(next['players'])['a']['x'],1);
    expect(obj(next['players'])['a']['y'],10);
  });
}
