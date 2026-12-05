var STUDENTS=[{id:1,name:"Иванов Иван"},{id:2,name:"Петрова Анна"},{id:3,name:"Сидоров Максим"}];
var SUBJECTS=["Алгебра","Геометрия","Русский язык","Литература","Информатика","Физика","История"];
var DAYS=["Пн","Вт","Ср","Чт","Пт"];
var SCHEDULE={
 "Пн":[["08:30","Алгебра","214"],["09:25","Русский язык","108"],["10:30","Информатика","305"],["11:30","История","112"]],
 "Вт":[["08:30","Физика","210"],["09:25","Геометрия","214"],["10:30","Литература","108"],["11:30","Информатика","305"]],
 "Ср":[["08:30","Русский язык","108"],["09:25","Алгебра","214"],["10:30","История","112"],["11:30","Физика","210"]],
 "Чт":[["08:30","Геометрия","214"],["09:25","Информатика","305"],["10:30","Алгебра","214"],["11:30","Литература","108"]],
 "Пт":[["08:30","Физика","210"],["09:25","Русский язык","108"],["10:30","История","112"]]
};
var KEY="school_diary_v1";
var grades=[];
function load(){
 try{var s=localStorage.getItem(KEY);if(s){grades=JSON.parse(s);return;}}catch(e){}
 grades=[
  {id:1,sid:1,subj:"Алгебра",val:5,date:"2026-12-01"},{id:2,sid:1,subj:"Алгебра",val:4,date:"2026-12-03"},
  {id:3,sid:1,subj:"Информатика",val:5,date:"2026-12-02"},{id:4,sid:1,subj:"Физика",val:3,date:"2026-12-04"},
  {id:5,sid:2,subj:"Русский язык",val:5,date:"2026-12-01"},{id:6,sid:2,subj:"Литература",val:4,date:"2026-12-02"},
  {id:7,sid:3,subj:"История",val:4,date:"2026-12-03"},{id:8,sid:3,subj:"Геометрия",val:2,date:"2026-12-04"}
 ];
}
function save(){try{localStorage.setItem(KEY,JSON.stringify(grades));}catch(e){}}
load();
var role="S",curStudent=1,curDay="Пн",pickMark=5,msg="",curSubj=SUBJECTS[0];
function fmt(d){var p=d.split("-");return p[2]+"."+p[1];}
function gh(v){return '<span class="g g'+v+'">'+v+'</span>';}
function nameOf(id){for(var i=0;i<STUDENTS.length;i++)if(STUDENTS[i].id==id)return STUDENTS[i].name;return "";}
function studentSelect(){
 var h='<select id="stu">';
 STUDENTS.forEach(function(s){h+='<option value="'+s.id+'"'+(s.id==curStudent?' selected':'')+'>'+s.name+'</option>';});
 return h+'</select>';
}
function viewStudent(){
 var mine=grades.filter(function(g){return g.sid==curStudent;});
 var h='<div class="card"><h2>Ученик</h2>'+studentSelect()+'</div>';
 h+='<div class="card"><h2>Расписание</h2><div class="days">';
 DAYS.forEach(function(d){h+='<button data-day="'+d+'" class="'+(d==curDay?'on':'')+'">'+d+'</button>';});
 h+='</div><div class="scroll"><table><tr><th>Время</th><th>Предмет</th><th>Каб.</th><th>Оценки</th></tr>';
 SCHEDULE[curDay].forEach(function(l){
  var gs=mine.filter(function(g){return g.subj==l[1];}).map(function(g){return gh(g.val);}).join('');
  h+='<tr><td>'+l[0]+'</td><td>'+l[1]+'</td><td>'+l[2]+'</td><td>'+gs+'</td></tr>';
 });
 h+='</table></div></div><div class="card"><h2>Успеваемость</h2><div class="scroll"><table><tr><th>Предмет</th><th>Оценки</th><th>Средний</th></tr>';
 SUBJECTS.forEach(function(s){
  var gs=mine.filter(function(g){return g.subj==s;});
  var avg=gs.length?(gs.reduce(function(a,g){return a+g.val;},0)/gs.length).toFixed(2):"—";
  h+='<tr><td>'+s+'</td><td>'+gs.map(function(g){return gh(g.val);}).join('')+'</td><td class="avg">'+avg+'</td></tr>';
 });
 return h+'</table></div></div>';
}
function viewTeacher(){
 var h='<div class="card"><h2>Выставить оценку</h2>'+studentSelect()+'<select id="subj">';
 SUBJECTS.forEach(function(s){h+='<option'+(s==curSubj?' selected':'')+'>'+s+'</option>';});
 h+='</select><input type="date" id="dt" value="'+new Date().toISOString().slice(0,10)+'"><div class="marks">';
 [5,4,3,2].forEach(function(v){h+='<button data-m="'+v+'" class="g'+v+(v==pickMark?' on':'')+'">'+v+'</button>';});
 h+='</div><button class="add" id="add">Добавить оценку</button><p class="msg">'+msg+'</p></div>';
 h+='<div class="card"><h2>Последние оценки</h2><div class="scroll"><table><tr><th>Дата</th><th>Ученик</th><th>Предмет</th><th>Оценка</th><th></th></tr>';
 grades.slice().sort(function(a,b){return a.date<b.date?1:(a.date>b.date?-1:b.id-a.id);}).slice(0,12).forEach(function(g){
  h+='<tr><td>'+fmt(g.date)+'</td><td>'+nameOf(g.sid)+'</td><td>'+g.subj+'</td><td>'+gh(g.val)+'</td><td><button class="del" data-del="'+g.id+'">Удалить</button></td></tr>';
 });
 return h+'</table></div></div>';
}
function render(){
 document.getElementById("rS").className=role=="S"?"on":"";
 document.getElementById("rT").className=role=="T"?"on":"";
 var app=document.getElementById("app");
 app.innerHTML=role=="S"?viewStudent():viewTeacher();
 var sj=document.getElementById("subj");if(sj)sj.onchange=function(){curSubj=sj.value;};
 var st=document.getElementById("stu");
 if(st)st.onchange=function(){curStudent=+st.value;msg="";render();};
 Array.prototype.forEach.call(app.querySelectorAll("[data-day]"),function(b){b.onclick=function(){curDay=b.getAttribute("data-day");render();};});
 Array.prototype.forEach.call(app.querySelectorAll("[data-m]"),function(b){b.onclick=function(){pickMark=+b.getAttribute("data-m");render();};});
 Array.prototype.forEach.call(app.querySelectorAll("[data-del]"),function(b){b.onclick=function(){var id=+b.getAttribute("data-del");grades=grades.filter(function(g){return g.id!=id;});save();render();};});
 var add=document.getElementById("add");
 if(add)add.onclick=function(){
  var id=grades.reduce(function(m,g){return Math.max(m,g.id);},0)+1;
  grades.push({id:id,sid:curStudent,subj:document.getElementById("subj").value,val:pickMark,date:document.getElementById("dt").value||new Date().toISOString().slice(0,10)});
  save();msg="Оценка добавлена: "+nameOf(curStudent);render();
 };
}
document.getElementById("rS").onclick=function(){role="S";msg="";render();};
document.getElementById("rT").onclick=function(){role="T";msg="";render();};
render();
