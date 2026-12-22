program LabIntegral;
uses CRT;
const
  MaxIter = 1000000;
var
  menu: array[1..5] of string = ('1. Ввести пределы', '2. Ввести шаг интегрирования',
  '3. Вычислить интеграл', '4. Вычислить погрешность', '5. Выход');
  pos: integer;
  keyInfo: System.ConsoleKeyInfo;
  uplim, lowlim, minStep, step, approxVal, exactVal,absError, relativError: real;
  data1, data2, data3: boolean;

procedure DrawMenu(activePos: integer);
var
  i: integer;
begin
  ClrScr;
  writeln('Выберите действие стрелками Вверх/Вниз и нажмите Enter:');
  writeln;
  for i := 1 to 5 do
  begin
    if i = activePos then
    begin
      TextColor(White);
      TextBackground(Black);
      writeln(menu[i], ' ');
      TextColor(Black);
      TextBackground(White);
    end
    else
      writeln(menu[i]);
  end;
end;

function read(data: string): real;
var s: string; ok: boolean;
begin
  repeat
    write(data);
    s := System.Console.ReadLine;
    ok := real.TryParse(s, result);
    if (ok = false) then writeln('Это не число! Попробуй снова.');
  until ok;
end;


function f(x: real): real;
begin
  result := x * x * x + x * x -2 * x +2;
end;

function perv(x: real): real;
begin
  result := (x * x * x * x)/4 + (x * x * x)/3 - x * x + 2 * x
end;

procedure InputLim(var upl, lowl: real);
begin
  writeln('Введите пределы интегрирования');
  upl := read('Верхний предел: ');
  while f(upl) < -2.2695 do
    upl := read('Меньше чем -2.2695 нельзя! Попробуй снова: ');
  lowl := read('Нижний предел: ');
  while (f(lowl) < -2.2695) or (lowl >= upl) or (upl - lowl < 1e-6) do
  begin
    if f(lowl) < -2.2695 then
      lowl := read('Меньше чем -2.2695 нельзя! Попробуй снова: ')
    else if (upl - lowl < 1e-6) then
      lowl := read('Отрезок слишком короткий!Попробуй снова: ')
    else
      lowl := read('Нижний предел больше верхнего или равен ему! Попробуй снова: ');
  end;
end;

function integral(lowl, upl, h: real): real;
var x, summ: real;
begin
   summ := 0; x := lowl;
   while x + h <= upl + 1e-9 do
   begin
     summ += f(x + h/2);
     x += h;
   end;
   if upl - x > 1e-12 then
     summ += f((x + upl)/2) * (upl - x) / h;
   result := summ * h; 
end;

function RelError(absErr, exact: real): real;
begin
 if exact = 0 then
   result := 0
 else
   result := (absErr/Abs(exact)) * 100;
end;

begin
  TextBackground(White);
  TextColor(Black);
  ClrScr;
  data1 := false; data2 := false; data3 := false;
  pos := 1;
  repeat
    DrawMenu(pos);
    keyInfo := System.Console.ReadKey(true);
    case keyInfo.Key of
      System.ConsoleKey.UpArrow:
        begin
          pos -= 1;
          if pos < 1 then pos := 5;
        end;
      System.ConsoleKey.DownArrow:
        begin
          pos += 1;
          if pos > 5 then pos := 1;
        end;
      System.ConsoleKey.Enter:
        begin
          ClrScr;
          case pos of
            1: begin
                 InputLim(uplim, lowlim);
                 writeln('Пределы записаны, нажми любую клавишу, чтобы продолжить!');
                 data1 := true; data3 := false;
                 if data2 and ((step > (uplim - lowlim)) or 
                 ((uplim - lowlim) / step > MaxIter)) then
                 begin
                   data2 := false;
                   writeln('Шаг не подходит, нажми любую клавишу, чтобы вернуться и изменить его!');
                 end;
                 System.Console.ReadKey(true);
               end;
            2: begin
                 minStep := 1e-6;
                 if data1 and ((uplim - lowlim) / MaxIter > minStep) then
                   minStep := (uplim - lowlim) / MaxIter;
                 step := read('Введите шаг интегрирования: ');
                 while (step < minStep) or (data1 and (step > uplim - lowlim)) do
                 begin
                   if step < minStep then
                     step := read('Шаг слишком маленький или отрицательный! Попробуй снова: ')
                   else
                     step := read('Шаг больше длины отрезка! Попробуй снова: ');
                 end;
                 data2 := true;
                 data3 := false;
                 writeln('Шаг записан, нажми любую клавишу, чтобы продолжить!');
                 System.Console.ReadKey(true);
               end;
            3: begin
                 if data1 and data2 then
                 begin
                   approxVal := integral(lowlim, uplim, step);
                   writeln('Интеграл: ', approxVal);
                   writeln('Нажми любую клавишу, чтобы продолжить!');
                   data3 := true;
                 end
                 else 
                   writeln('Пункты 1 и 2 не выполнены! Нажми любую клавишу, чтобы вернуться.');
                   System.Console.ReadKey(true);
               end;
             4: begin
                 if data3 then
                 begin
                   exactVal := perv(uplim) - perv(lowlim);
                   absError := Abs(exactVal - approxVal);
                   relativError := RelError(absError, exactVal);
                   writeln('Численное значение: ', approxVal);
                   writeln('Точное значение: ', exactVal);
                   writeln('Абсолютная погрешность: ', absError);
                   writeln('Относительная погрешность: ', relativError, ' %');
                   writeln('Нажми любую клавишу, что бы вернуться.');
                 end
                 else 
                   writeln('Сначала вычислите интеграл в пункте 3! Нажми любую клавишу, чтобы вернуться.');
                 System.Console.ReadKey(true);
                end;
          end;
        end;
    end;
  until (keyInfo.Key = System.ConsoleKey.Enter) and (pos = 5);
end.