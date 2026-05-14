function varargout = rat1_RS_interval(varargin)

% ---------- ИНСТРУКЦИЯ ----------
% для работы программы необходимо чтобы в папке лежали все 3 файла
% (rat1_QRS_interlval.m, rat1_QRS_interlval.fig, ReadEDF.m)
% 1) Кнопка Открыть - открытие нового edf файла с ЭКГ записью
% после открытия файла выводиться в окне слева динамика ЧСС во время записи
% можно выбрать участок усреднения кардиокомплексов исходя из динамики ЧСС
% 2) Кнопка Расчет - усреднение кардиокомплексов
% усредненный кардиокомплекс выводиться в среднем окне 
% в таблице ниже выводятся измеряемые параметры
% 3) Кнопка Добавить позволяет добавить измеренные параметры в таблицу для
% сохранения
% Затем можно открыть новый файл (п. 1)
% 4) Кнопка Сохранить - сохранение в 2 эксель файла (таблица с данными и
% усредненные кардиокоплексы) всех добавленных измерений

% RAT1_QRS_INTERVAL MATLAB code for rat1_QRS_interval.fig ---- 2 ВЕРСИЯ ---
%      RAT1_QRS_INTERVAL, by itself, creates a new RAT1_QRS_INTERVAL or raises the existing
%      singleton*.
%
%      H = RAT1_QRS_INTERVAL returns the handle to a new RAT1_QRS_INTERVAL or the handle to
%      the existing singleton*.
%
%      RAT1_QRS_INTERVAL('CALLBACK',hObject,eventData,handles,...) calls the local
%      function named CALLBACK in RAT1_QRS_INTERVAL.M with the given input arguments.
%
%      RAT1_QRS_INTERVAL('Property','Value',...) creates a new RAT1_QRS_INTERVAL or raises the
%      existing singleton*.  Starting from the left, property value pairs are
%      applied to the GUI before rat1_QRS_interval_OpeningFcn gets called.  An
%      unrecognized property name or invalid value makes property application
%      stop.  All inputs are passed to rat1_QRS_interval_OpeningFcn via varargin.
%
%      *See GUI Options on GUIDE's Tools menu.  Choose "GUI allows only one
%      instance to run (singleton)".
%
% See also: GUIDE, GUIDATA, GUIHANDLES

% Edit the above text to modify the response to help rat1_QRS_interval

% Last Modified by GUIDE v2.5 19-Jan-2021 14:48:50

% Begin initialization code - DO NOT EDIT
gui_Singleton = 1;
gui_State = struct('gui_Name',       mfilename, ...
                   'gui_Singleton',  gui_Singleton, ...
                   'gui_OpeningFcn', @rat1_QRS_interval_OpeningFcn, ...
                   'gui_OutputFcn',  @rat1_QRS_interval_OutputFcn, ...
                   'gui_LayoutFcn',  [] , ...
                   'gui_Callback',   []);
if nargin && ischar(varargin{1})
    gui_State.gui_Callback = str2func(varargin{1});
end

if nargout
    [varargout{1:nargout}] = gui_mainfcn(gui_State, varargin{:});
else
    gui_mainfcn(gui_State, varargin{:});
end
% End initialization code - DO NOT EDIT

%------  ЗАПУСК  ----------
% --- Executes just before rat1_QRS_interval is made visible.
function rat1_QRS_interval_OpeningFcn(hObject, eventdata, handles, varargin)
% This function has no output args, see OutputFcn.
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
% varargin   command line arguments to rat1_QRS_interval (see VARARGIN)
% Choose default command line output for rat1_QRS_interval
handles.output = hObject;

% Update handles structure
guidata(hObject, handles);

set(handles.pushbutton2,'enable','off') % Добавить
set(handles.pushbutton5,'enable','off') % Сохранить
set(handles.pushbutton6,'enable','off') % Проверка определения пиков
set(handles.pushbutton7,'enable','off') % Сравнение разных комплексов
global sig2

Numb=1;
NT=2;
NT2=0;
save('data_GUI','NT','NT2','Numb');

[filename, pathname] = uigetfile( ...       %вызов диалогового окна для выбора файлов
{  '*.edf','EDF-files (*.edf)'; ...            %изначально показывает файлы в папке с расширением txt
   '*.*',  'All Files (*.*)'}, ...               %можно выбрать показывать все файлы
   'Please pick two files with data', ...   %Заголовок диалогового окна
   'MultiSelect', 'on');   


[dataS, header]=ReadEDF([pathname filename]);

sig2=dataS{1,2};

save('data_GUI','sig2','-append')
FiltrSig(handles)
load('data_GUI','Rwave','sig2')


minHR=0.2;
[~,Rwave] = findpeaks(sig2,'MinPeakHeight',minHR,...
                                    'MinPeakDistance',200); 
% получение названия столбца
save('data_GUI','filename','-append')
FileName(handles);


%save('data_GUI','Rwave','sig2','filename','minHR','pathname','-append')
save('data_GUI','Rwave','filename','minHR','pathname','-append')

Plotchss(handles);

%save('data_GUI','Rwave','sig2','filename','minHR','NT','-append')
save('data_GUI','Rwave','filename','minHR','NT','-append')



% UIWAIT makes rat1_QRS_interval wait for user response (see UIRESUME)
% uiwait(handles.figure1);

function FiltrSig(handles)
load('data_GUI','sig2');

% устранение дрейфа базовой линии
check1=get(handles.checkbox1, 'value');
if check1==1
sig2s = smooth(sig2,2000,'loess');
sig3=sig2-sig2s;
figure(10)
subplot(3,1,1),plot(sig2), title ('устранение дрейфа базовой линии');
subplot(3,1,2),plot(sig2s);
subplot(3,1,3),plot(sig3);
sig2=sig3;
end

% полосовой фильтр 48-52 Гц
sig2f=sig2s;
% sig2f=bandstop(sig2,[48 52],2000);
% sig2=sig2f;
% figure(11)
% subplot(2,1,1),plot(sig3);
% subplot(2,1,2),plot(sig2);

axes(handles.axes6);
plot(sig3(1:2000)),title('без фильтра'); %без фильтра

% axes(handles.axes7),title('с фильтром');
% plot(sig2(1:2000));

minHR=get(handles.edit5,'string');
minHR=str2double(minHR);
minDist=get(handles.edit10,'string');
minDist=str2double(minDist);

[~,Rwave] = findpeaks(sig2,'MinPeakHeight',minHR,...
                                    'MinPeakDistance',minDist); 

save('data_GUI','Rwave','sig2','sig3','sig2f','-append')


function FileName(handles)
load('data_GUI','filename');


fileN(1)='N';
for i=1:(length(filename)-4)
    switch filename(i)
        case ' '
            fileN(i+1)='_';
        case '.'
            fileN(i+1)='_';
        case 'Э'
            fileN(i+1)='E';
        case 'К'
            fileN(i+1)='K';
        case 'Г'
            fileN(i+1)='G';
            
        case 'а'
            fileN(i+1)='a';
        case 'б'
            fileN(i+1)='b';
        case 'в'
            fileN(i+1)='v';
        case 'г'
            fileN(i+1)='g';
        case 'д'
            fileN(i+1)='d';
        case 'е'
            fileN(i+1)='e';
        case 'ж'
            fileN(i+1)='j';
        case 'з'
            fileN(i+1)='z';
        case 'и'
            fileN(i+1)='i';
        case 'й'
            fileN(i+1)='y';
        case 'к'
            fileN(i+1)='k';
        case 'л'
            fileN(i+1)='l';
        case 'м'
            fileN(i+1)='m';
        case 'н'
            fileN(i+1)='n';
        case 'о'
            fileN(i+1)='o';
        case 'п'
            fileN(i+1)='p';
        case 'р'
            fileN(i+1)='r';
        case 'с'
            fileN(i+1)='s';
        case 'т'
            fileN(i+1)='t';
        case 'у'
            fileN(i+1)='u';
        case 'ф'
            fileN(i+1)='f';
        case 'х'
            fileN(i+1)='h';
        case 'ц'
            fileN(i+1)='c';
        case 'ч'
            fileN(i+1)='c';
            i=i+1;
            fileN(i+1)='h';
        case 'ш'
            fileN(i+1)='s';
            i=i+1;
            fileN(i+1)='h';
        case 'щ'
            fileN(i+1)='s';
            i=i+1;
            fileN(i+1)='h';
        case 'ъ'
            i=i+1;
        case 'ы'
            fileN(i+1)='y';
        case 'ь'
            i=i+1;
        case 'э'
            fileN(i+1)='e';
        case 'ю'
            fileN(i+1)='y';
            i=i+1;
            fileN(i+1)='u';
        case 'я'
            fileN(i+1)='y';
            i=i+1;
            fileN(i+1)='a';
        otherwise
            fileN(i+1)=filename(i);
    end
end

fileN
save('data_GUI','fileN','-append');


function Plotchss(handles)
load('data_GUI','Rwave','filename','fileN');

lRwave=length(Rwave);
RRs=0;
n=0;
t=0;
T=0;
Ts=0;
nt=0;
rrt=0;
rrts=0;
ii=1; %счетчик сред знач пиков в 1 с
for i=1:(lRwave-1)
    RR(i)=(((Rwave(i+1)-Rwave(i))*0.0005));
    if i==1
        T(i)=RR(i);
    else
        T(i)=(T(i-1)+RR(i));
    end
    chss(i)=(60/((Rwave(i+1)-Rwave(i))*0.0005));
    RRs=RRs+RR(i);
    n=n+1;
    N(i)=n; %вектор номеров RR интервалов
    
    %среднее значение рр инт за 1 с
    Ts=Ts+RR(i);
    if Ts<1
        rrt=rrt+RR(i);
        nt=nt+1;
    else
        rrts=rrt/nt;
        chssts(ii)=60/rrts;
        Nchssts(ii)=ii;
        ii=ii+1;
        nt=0;
        rrt=0;
        Ts=Ts-1;
    end
end

axes(handles.axes1);
plot(chssts)
ax1=gca;
ax1.XLim=[0 ii];
xlabel('time, s');
ylabel('chss/min');
grid on

axes(handles.axes2);
ax2=gca;
ax2.XLim=[0 lRwave];
ax2.XAxisLocation='top';
xlabel('Rwave №');
NRat(1)=filename(1); NRat(2)=filename(2);
NRat(3)=filename(3); NRat(4)=filename(4);
title(fileN)

save('data_GUI','Rwave','filename','RR','-append')


function PlotQRSsred(handles)
tic
global sig2
%load('data_GUI','Rwave','sig2','sig3','sig2f','filename','NT','T1');
load('data_GUI','Rwave','sig3','sig2f','filename','NT','T1');

long1=get(handles.popupmenu4,'Value');
if long1==1
    set(handles.edit1,'String',num2str(2));
    set(handles.edit2,'String',num2str(length(Rwave)-3));
end

N1=get(handles.edit1,'string');%номер пика - начало усреднения
N1=str2double(N1);
NN=get(handles.edit2,'string');%кол-во пиков усреднения
NN=str2double(NN);

% проверка с фильтром или без
check1=get(handles.checkbox4, 'value'); % фильтр для общего расчета

if check1==0
    sig2=sig3;
else
    sig2=sig2f;
end

%---------------------усреднение QRS-----------------------
if (N1+NN)>length(Rwave)
 d = dialog('Position',[300 300 350 150],'Name','My Dialog');

    txt = uicontrol('Parent',d,...
               'Style','text',...
               'Position',[20 80 310 40],...
               'String','Заданные параметры усреднения превышают количество R пиков в ЭКГ, измените Начальный пик или Кол-во пиков');

    btn = uicontrol('Parent',d,...
               'Position',[85 20 70 25],...
               'String','Close',...
               'Callback','delete(gcf)');

else
%нахождение максимального RR
Nr=0;
meanRR=0;
for i=N1:(N1+NN)
    rr(i)=(Rwave(i+1)-Rwave(i));
    meanRR=meanRR+Rwave(i+1)*0.0005-Rwave(i)*0.0005;
    Nr=Nr+1;
end
meanRR=meanRR/Nr;
max(rr);
std(rr);
mean(rr);
MAXrr=max(rr(rr~=max(rr)));
if max(rr)>((mean(rr)+2*std(rr)))
    MAXrr=((mean(rr)+2*std(rr))); %max(rr(rr~=max(rr)))
else
    MAXrr=max(rr);
end

RRmax=round(MAXrr/2);%----------------------

%усреднение с достроение 0 линией до 651
for i=N1:(N1+NN)
    X=Rwave(i);
    xs1=X-RRmax;
    xs2=X+RRmax;
    x1=X-300;
    x2=X+350;
    j=0;
    if i==N1
        for i=x1:x2
            if (i<xs1)||(i>xs2)
                j=j+1;
                QRSs1(j)=0;
            else
                j=j+1;
                QRSs1(j)=sig2(i);
            end
        end
    else
        for i=x1:x2
            if (i<xs1)||(i>xs2)
                j=j+1;
                QRSs1(j)=0;
            else
                j=j+1;
                QRSs1(j)=QRSs1(j)+sig2(i);
            end
        end
    end
end
for i=1:j
    QRSs1(i)=QRSs1(i)/(NN+1);
end
%% -------- определение нулевой линии --------------
i=0;
h=0;
while h==0
    i=i+1;
    h=QRSs1(i);
    jx1=i;
end
l=length(QRSs1);
i=l;
h=0;
while h==0
    i=i-1;
    h=QRSs1(i);
    jx2=i;
end
h=QRSs1(jx1);

%выравнивание QRS комплекса по нулевой линии
for i=jx1:jx2
    QRSs1(i)=QRSs1(i)-h;
end

%% ---------------- определение / нахождение пиков -------------
fs = 2000;
L = length(QRSs1);
t = (0:L-1)/fs;

% нахождение пиков P R T
hQRT=str2double(get(handles.edit8,'string'));

check3=get(handles.checkbox3, 'value');
[amp, ind] = findpeaks(QRSs1, 'MINPEAKHEIGHT', hQRT, 'MINPEAKDISTANCE', 20);
if check3==1
    QRSsP=-QRSs1(1:300);
    hSp=str2double(get(handles.edit9,'string'));
    [~, indp] = findpeaks(QRSsP, 'MINPEAKHEIGHT', hSp, 'MINPEAKDISTANCE', 20);
    ind(3)=ind(2);
    ind(2)=ind(1);
    ind(1)=indp(1);
end


check2=get(handles.checkbox2, 'value'); %проверка галочки не определения Т
if check2==1
    ind(3)=length(QRSs1);
end

if length(ind)<3
    axes(handles.axes5);
    plot(t, QRSs1);
    grid on;
    xlabel('t, s');
    ylabel('amplitude');
    save('data_GUI','t','-append')
    % сообщение об ошибке (не определились все пики)
    d = dialog('Position',[300 300 250 150],'Name','My Dialog');

    txt = uicontrol('Parent',d,...
               'Style','text',...
               'Position',[20 80 210 40],...
               'String','Пики P, R, T не определены, измените min высоту определения пиков');

    btn = uicontrol('Parent',d,...
               'Position',[85 20 70 25],...
               'String','Close',...
               'Callback','delete(gcf)');
    
else
    
for i=ind(2):L
    QRSs1_inver(i)=-QRSs1(i);
end
%проверка того что пик S лежит ниже 0
N0=0;
for i=ind(2):ind(3)
    if QRSs1(i)<0
       N0=N0+1;
    end
end
if N0>0
    hSp=str2double(get(handles.edit9,'string'));
    [amp2, ind1] = findpeaks(QRSs1_inver, 'MINPEAKHEIGHT', hSp, 'MINPEAKDISTANCE', 180);
else
    ind1=1;
end

%   определение конца Т
check2=get(handles.checkbox2, 'value'); %проверка галочки не определения Т
if check2==1
else
    long2=get(handles.popupmenu5,'Value'); % автоматическое или ручное определение Т
    if long2==1
         iT=ind(3);
        while QRSs1(iT)>0.001
            iT=iT+1;
        end
    else
        iT=str2double(get(handles.edit7,'String'));
    end
end

%  определение Q
load('data_GUI','data','NT2','fileN');
dd=diff(QRSs1);
iQ=ind(2)-10; %отсупаем от R пика на небольшое растояние
while dd(iQ)>0.001
    iQ=iQ-1;
end

check2=get(handles.checkbox2, 'value'); %проверка галочки не определения Т
if check2==1
    long2=get(handles.popupmenu5,'Value'); % автоматическое или ручное определение Т
    if long2==1
         iT=iQ;
    else
        iT=str2double(get(handles.edit7,'String'));
    end
    
end

% определение начала P
iP=ind(1)-15; %отсупаем от R пика на небольшое растояние
while dd(iP)>0.0005 || QRSs1(iP)>0.01
    iP=iP-1;
end

%% определение ширины Т на 50%

if get(handles.checkbox2,'Value')==0
    T50_1=ind(3);
    while QRSs1(T50_1)>(amp(3)/2)
        T50_1=T50_1-1;
    end

    T50_2=ind(3);
    while QRSs1(T50_2)>(amp(3)/2)
        T50_2=T50_2+1;
    end

    T50=(T50_2-T50_1)*0.0005;
else
    T50=0;
end
%% определение средней ЧСС по всему ЭКГ
Nr=0;
meanHR=0;
for i=1:(length(Rwave)-1)
    meanHR=meanHR+Rwave(i+1)*0.0005-Rwave(i)*0.0005;
    Nr=Nr+1;
end
meanHR=meanHR/Nr;
meanHR=60/meanHR;


%% Определение RMSSD
load('data_GUI','RR')
RMSSD=0;
n=0;
for i=N1:(N1+NN-1)
    %RMSSD=(((R2-R1)^2+(R3-R2)^2 )/2)^(1/2)
    RMSSD=RMSSD+(RR(i+1)-RR(i))^2;
    n=n+1;
    RRint(n)=RR(i);
end
RMSSD=(RMSSD/(NN-1))^(1/2);

%% Определение pNN3 - процент RR-интервалов синусового происхождения, отличающихся от предыдущего более чем на 3 мс
NRR3=0;
for i=N1:(N1+NN-1)
    RRdiv=RR(i+1)-RR(i);
    RRdivb(i)=RR(i+1)-RR(i);
    
    if abs(RRdiv)>0.003
        NRR3=NRR3+1;
    end
end
pNN3=(NRR3/n)*100;

%% Определение SDAvgHR

Ts=0;
nt=0;
rrt=0;
ii=1;
for i=1:length(RR)
    Ts=Ts+RR(i);
    if Ts<=60
        rrt=rrt+RR(i);
        nt=nt+1;
    else
        rrts(ii)=rrt/nt;
        chssts(ii)=60/rrts(ii);
        Nchssts(ii)=ii;
        ii=ii+1;
        nt=0;
        rrt=0;
        Ts=Ts-60;
    end
    if i==length(RR)
        rrts(ii)=rrt/nt;
        chssts(ii)=60/rrts(ii);
        Nchssts(ii)=ii;
        ii=ii+1;
    end
end

SDAvgHR=std(chssts);
SDAvgRR=std(rrts);


% Стандартные отклонения
RRstd=std(RRint);

%% ------- рисует пики на графике --------------
axes(handles.axes5); 
plot(t, QRSs1)
hold on; grid on
plot(t(ind(1)), QRSs1(ind(1)), 'og')    % P
plot(t(iQ),QRSs1(iQ),'ob')              % Q
plot(t(ind(2)), QRSs1(ind(2)), 'or')    % R
plot(t(ind1(1)), QRSs1(ind1(1)), 'oc')  % S
plot(t(ind(3)), QRSs1(ind(3)), 'om')    % T
plot(t(iT),QRSs1(iT),'ok')
plot(t(iP),QRSs1(iP),'ok')
hold off;
legend('ECG', 'P', 'Q','R','S','T')
xlabel('t, s')
ylabel('amplitude')

hP=QRSs1(ind(1));
hR=QRSs1(ind(2));
hT=QRSs1(ind(3));
hQ=QRSs1(iQ);
hS=-(QRSs1_inver(ind1(1)));


% определение QT и QTc
QT=(iT-iQ)*0.0005;
QTc=QT/(meanRR)^(1/3);
meanHRpart=60/meanRR; %?

% определение ширины QRS
QRS=(ind1(1)-iQ)*0.0005;

% определение PQ
PQ=(iQ-iP)*0.0005;

% определение интервала RT и RTc
RT=(ind(3)-ind(2))*0.0005;
RTc=RT/(meanRR)^(1/3);


% Интеграл площадь под Т
%до пика, после пика, вместе и отношение площадей
SdoT=0;
for i=ind1(1):ind(3)
    if QRSs1(i)>0
        SdoT=SdoT+QRSs1(i);
    end
end
SposleT=0;
for i=ind(3):iT
    if QRSs1(i)>0
    SposleT=SposleT+QRSs1(i);
    end
end
SsumT=SdoT+SposleT;
Sdo_posle=SdoT/SposleT;

% расчет коэффициента ковариации cov
type_cov=get(handles.ui_covRT,'SelectedObject');
type_cov.Tag;
load('data_GUI','sig3','minHR');

switch type_cov.Tag
    case 'radiobutton1'
        sig2_cov=sig3; % без фильра
        % ищем пики для картинки
        [AmpRwave,Rwave] = findpeaks(sig2_cov(1:2000),'MinPeakHeight',minHR,'MinPeakDistance',70);
        for i=1:(length(Rwave)-1)
            [~,wave] = findpeaks(sig2_cov(Rwave(i):Rwave(i+1)),'MinPeakHeight',(minHR/4),'MinPeakDistance',70);
            Twave(i)=wave(1)+Rwave(i);
        end

        axes(handles.axes6);
        plot(sig2_cov(1:2000))
        hold on
        plot(Rwave,sig2_cov(Rwave),'rv','MarkerFaceColor','r');
        plot(Twave,sig2_cov(Twave),'rv','MarkerFaceColor','b');
        hold off
        
        % ищем пики для расчета
        [AmpRwave,Rwave] = findpeaks(sig2_cov,'MinPeakHeight',minHR,'MinPeakDistance',70);
        for i=1:(length(Rwave)-1)
            [~,wave] = findpeaks(sig2_cov(Rwave(i):Rwave(i+1)),'MinPeakHeight',(minHR/4),'MinPeakDistance',70);
            Twave(i)=wave(1)+Rwave(i);
            RTarray(i)=Twave(i)-Rwave(i);
        end
        covRT=std(RTarray)/mean(RTarray);

    case 'radiobutton2'
        sig2_cov=sig2; %с фильтром
        
        % ищем пики для картинки
        
        [AmpRwave,Rwave] = findpeaks(sig2_cov(1:2000),'MinPeakHeight',minHR,'MinPeakDistance',70);
        for i=1:(length(Rwave)-1)
            [~,wave] = findpeaks(sig2_cov(Rwave(i):Rwave(i+1)),'MinPeakHeight',(minHR/4),'MinPeakDistance',70);
            Twave(i)=wave(1)+Rwave(i);
        end
        
        axes(handles.axes7);
        plot(sig2_cov(1:2000))
        hold on
        plot(Rwave,sig2_cov(Rwave),'rv','MarkerFaceColor','r');
        plot(Twave,sig2_cov(Twave),'rv','MarkerFaceColor','b');
        hold off
        
        % ищем пики для расчета
        [AmpRwave,Rwave] = findpeaks(sig2_cov,'MinPeakHeight',minHR,'MinPeakDistance',70);
        for i=1:(length(Rwave)-1)
            [~,wave] = findpeaks(sig2_cov(Rwave(i):Rwave(i+1)),'MinPeakHeight',(minHR/4),'MinPeakDistance',70);
            Twave(i)=wave(1)+Rwave(i);
            RTarray(i)=Twave(i)-Rwave(i);
        end
        covRT=std(RTarray)/mean(RTarray);
    case 'radiobutton3'
        covRT=0;
end


%% Ввод данных в таблицу
data(1,1)=hP;
data(1,2)=hQ;
data(1,3)=hR;
data(1,4)=hS;
data(1,5)=hT;
data(1,6)=PQ;
data(1,7)=QT;
data(1,8)=QTc; %стабилизированный интервал QT
data(1,9)=QRS;
data(1,10)=meanRR;
data(1,11)=meanHRpart; % ЧСС выбранного участка
data(1,12)=meanHR; %средняя ЧСС
data(1,13)=RMSSD;
data(1,14)=RRstd;
data(1,15)=pNN3;
data(1,16)=SDAvgHR;
data(1,17)=SDAvgRR;
data(1,18)=RT;
data(1,19)=RTc;
data(1,20)=SdoT;
data(1,21)=SposleT;
data(1,22)=Sdo_posle;
data(1,23)=SsumT;
data(1,24)=T50;


set(handles.uitable1,'Data',data,'ColumnWidth',{40 40 40 40 40 40 40 40 40 40 50 50 50 50 50 60 60 40 40 40 40 40 40 40});
%save('data_GUI','Rwave','sig2','filename','QRSs1','ind','ind1','iT','iQ','t','data','hS','-append');
save('data_GUI','Rwave','filename','QRSs1','ind','ind1','iT','iQ','t','data','hS','-append');

VariableNames={'P','Q', 'R', 'S', 'T','PQ','QT','QTc','QRS','meanRR','meanHRpart','meanHR','RMSSD','RRstd','pNN3','SDAvgHR','SDAvgRR','RT','RTc','SdoT','SposleT','Sdo_posle','SsumT','T50'};
data=array2table(data,'VariableNames',VariableNames);
fileN=cellstr(fileN);
T1=[fileN,data(1,:)];
save('data_GUI','T1','-append');
end

% включение кнопок
set(handles.pushbutton2,'enable','on') % Добавить
set(handles.pushbutton6,'enable','on') % Проверка определения пиков
set(handles.pushbutton7,'enable','on') % Сравнение разных комплексов
toc
end


function SaveQRStable(handles)
load('data_GUI','NT','NT2');
if NT==1
    % сохранение таблицы амплитуд пиков
    load('data_GUI','Numb','T1','T','fileN')
    data=get(handles.uitable1,'Data');
    
    VariableNames={'P','Q', 'R', 'S', 'T','PQ','QT','QTc','QRS','meanRR','meanHRpart','meanHR','RMSSD','RRstd','pNN3','SDAvgHR','SDAvgRR','RT','RTc','SdoT','SposleT','Sdo_posle','SsumT','T50'};
    data=array2table(data,'VariableNames',VariableNames);
    fileN=cellstr(fileN);
    T1=[fileN,data(1,:)];
    if Numb==1
        T=T1;
        Numb=0;
        save('data_GUI','Numb','-append')
    else
        T=[T;T1];
    end
    
    % сохранение QRS
    load('data_GUI','QRSs1','Tqrs','fileN')
    NT=2;
    save('data_GUI','NT','-append')
    
    fileN=cellstr(fileN);
    size(fileN)

    Tqrs1=array2table(QRSs1','VariableNames',fileN);
    Tqrs=[Tqrs,Tqrs1];
    save('data_GUI','T','Tqrs','Tqrs1','NT','-append')
end
if NT2==1
    %сохранение таблицы
    load('data_GUI','Numb','T2','T')
    if Numb==1
        T=T2;
        Numb=0;
    else
        T=[T;T2];
    end
    %сохранение QRS
    load('data_GUI','QRSs2','Tqrs','fileN2') 

    Tqrs2=array2table([fileN,QRSs2']);
    Tqrs=[Tqrs,Tqrs2];
    NT2=2;
    save('data_GUI','T','Tqrs','NT2','-append')
    
end


% --- Outputs from this function are returned to the command line.
function varargout = rat1_QRS_interval_OutputFcn(hObject, eventdata, handles) 
% varargout  cell array for returning output args (see VARARGOUT);
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Get default command line output from handles structure
varargout{1} = handles.output;


% -------параметры усреднения первой крысы----------
function edit1_Callback(hObject, eventdata, handles)
PlotQRSsred(handles);

function edit1_CreateFcn(hObject, eventdata, handles)

if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end

function edit2_Callback(hObject, eventdata, handles)
PlotQRSsred(handles);

function edit2_CreateFcn(hObject, eventdata, handles)
% hObject    handle to edit2 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end
%----------

% -------открытие файла 1 крысы-----------------
function pushbutton1_Callback(hObject, eventdata, handles)
global sig2
% очистка осей
cla(handles.axes1)
cla(handles.axes2)
cla(handles.axes5)
cla(handles.axes6)
cla(handles.axes7)
% выключение кнопок
set(handles.pushbutton2,'enable','off') % Добавить
set(handles.pushbutton6,'enable','off') % Проверка определения пиков
set(handles.pushbutton7,'enable','off') % Сравнение разных комплексов

SaveQRStable(handles)

NT=2;
[filename,pathname] = uigetfile( ...       %вызов диалогового окна для выбора файлов
{  '*.edf','EDF-files (*.edf)'; ...            %изначально показывает файлы в папке с расширением txt
   '*.*',  'All Files (*.*)'}, ...               %можно выбрать показывать все файлы
   'Please pick two files with data', ...   %Заголовок диалогового окна
   'MultiSelect', 'on');   

[dataS, header]=ReadEDF([pathname filename]);

sig2=dataS{1,2};

save('data_GUI','sig2','-append');
FiltrSig(handles);
load('data_GUI','Rwave','sig2');

minHR=0.2;
[~,Rwave] = findpeaks(sig2,'MinPeakHeight',minHR,...
                                    'MinPeakDistance',300);             

%save('data_GUI','Rwave','sig2','filename','minHR','NT','pathname','-append');
save('data_GUI','Rwave','filename','minHR','NT','pathname','-append');

% получение названия столбца
FileName(handles);

Plotchss(handles);
PlotQRSsred(handles);

%save('data_GUI','Rwave','sig2','filename','-append');
save('data_GUI','Rwave','filename','-append');



% ------- Добавление таблицы и QRS 1 крысы  в файл ---------
function pushbutton2_Callback(hObject, eventdata, handles)
load('data_GUI','NT','fileN');
if NT==2
    NT=1;
end
'Добавлено'
fileN

% включение кнопки
set(handles.pushbutton5,'enable','on') % Сохранить

save('data_GUI','NT','-append');




% ------- Добавление таблицы и QRS 2 крысы  в файл ---------
function pushbutton4_Callback(hObject, eventdata, handles)
load('data_GUI','NT2');
if NT2==2
    NT2=1;
end
save('data_GUI','NT2','-append');




%------проверка правильности определени R пиков 1 крысы------
function edit5_Callback(hObject, eventdata, handles)
global sig2
%load('data_GUI','Rwave','sig2','filename','minHR')
load('data_GUI','Rwave','filename','minHR')

minHR=get(handles.edit5,'string');
minHR=str2double(minHR);
minDist=get(handles.edit10,'string');
minDist=str2double(minDist);

[~,Rwave] = findpeaks(sig2,'MinPeakHeight',minHR,...
                                    'MinPeakDistance',minDist); 

save('data_GUI','Rwave','sig2','filename','minHR','-append');
Plotchss(handles)
load('data_GUI','Rwave','sig2','filename','minHR')
figure(2);
f=figure(2);
set (f, 'Position', [10 200 1000 550]);
plot(sig2)
hold on
plot(Rwave,sig2(Rwave),'rv','MarkerFaceColor','r');
hold off

%save('data_GUI','Rwave','sig2','filename','minHR','-append');
save('data_GUI','Rwave','filename','minHR','-append');

function edit5_CreateFcn(hObject, eventdata, handles)
% hObject    handle to edit5 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


%---------   Сохранение файла   ------------
function pushbutton5_Callback(~, eventdata, handles)
SaveQRStable(handles)

load('data_GUI','T','Tqrs')
[file,path]=uiputfile('*.xls','Сохранение таблицы амплитуд пиков');
filename = fullfile(path,file);
writetable(T,filename);%сохранение в xls файл

[file,path]=uiputfile('*.xls','Сохранение QRS комплексов');
filename = fullfile(path,file);
writetable(Tqrs,filename);%сохранение в xls файл



% ---------  Проверка определения пиков QRST  -----------
function pushbutton6_Callback(hObject, eventdata, handles)
load('data_GUI','QRSs1','ind','ind1','t','fileN','NT2');
dd=diff(QRSs1);
i=290;
while dd(i)>0
    i=i-1;
end

figure(4),plot(dd);

f=figure(3);
set (f, 'Position', [50 250 550 400]) ;
plot(QRSs1)
hold on; grid on
plot((ind(1:3:end)), QRSs1(ind(1:3:end)), 'og')
plot((ind(2:3:end)), QRSs1(ind(2:3:end)), 'or')
plot((ind(3:3:end)), QRSs1(ind(3:3:end)), 'om')
plot((ind1), QRSs1(ind1), 'oc')
plot(i,QRSs1(i),'ob')
hold off;
xlabel(' ')
ylabel('amplitude')
title(fileN)
if NT2>0
    load('data_GUI','QRSs2','ind2','ind12','fileN2');
f2=figure(4);
set (f2, 'Position', [650 250 550 400]) 
plot(t, QRSs2)
hold on; grid on
plot(t(ind2(1:3:end)), QRSs2(ind2(1:3:end)), 'og')
plot(t(ind2(2:3:end)), QRSs2(ind2(2:3:end)), 'or')
plot(t(ind2(3:3:end)), QRSs2(ind2(3:3:end)), 'om')
plot(t(ind12), QRSs2(ind12), 'oc')
hold off;
xlabel('t, s')
ylabel('amplitude')
title(fileN2)
end


% -------- Конец пика Т -------
function edit7_Callback(hObject, eventdata, handles)
% hObject    handle to edit7 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
PlotQRSsred(handles)


% --- Executes during object creation, after setting all properties.
function edit7_CreateFcn(hObject, eventdata, handles)
% hObject    handle to edit7 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


%------ параметры опредеения qrst пиков ------
function edit8_Callback(hObject, eventdata, handles)
% hObject    handle to edit8 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
function edit8_CreateFcn(hObject, eventdata, handles)

if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end

function edit9_Callback(hObject, eventdata, handles)
% hObject    handle to edit9 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
function edit9_CreateFcn(hObject, eventdata, handles)
% hObject    handle to edit9 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: edit controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- устранение дрейфа базовой линии ---
function checkbox1_Callback(hObject, eventdata, handles)
global sig2
load('data_GUI','filename','pathname')
[dataS, header]=ReadEDF([pathname filename]);
sig2=dataS{1,2};

check1=get(handles.checkbox1, 'value');
if check1==1
sig2s = smooth(sig2,1000,'loess');
sig3=sig2-sig2s;
% figure(10)
% subplot(3,1,1),plot(sig2);
% subplot(3,1,2),plot(sig2s);
% subplot(3,1,3),plot(sig3);
sig2=sig3;
else
    close(10);
end

minHR=0.2;
[~,Rwave] = findpeaks(sig2,'MinPeakHeight',minHR,...
                                    'MinPeakDistance',50); 

save('data_GUI','Rwave','sig2','filename','minHR','-append');
% получение названия столбца
FileName(handles)


save('data_GUI','fileN','-append');
Plotchss(handles);
PlotQRSsred(handles);

save('data_GUI','Rwave','sig2','filename','fileN','-append');


% Hint: get(hObject,'Value') returns toggle state of checkbox1


% --- Executes on button press in pushbutton7.
function pushbutton7_Callback(hObject, eventdata, handles)
Srav_2rat


% --- Executes on button press in checkbox2.
function checkbox2_Callback(hObject, eventdata, handles)
% hObject    handle to checkbox2 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
%PlotQRSsred(handles)


% --- Executes on mouse press over figure background.
function figure1_ButtonDownFcn(hObject, eventdata, handles)
% hObject    handle to figure1 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)


% --- Executes on selection change in popupmenu4.
function popupmenu4_Callback(hObject, eventdata, handles)
PlotQRSsred(handles)


% --- Executes during object creation, after setting all properties.
function popupmenu4_CreateFcn(hObject, eventdata, handles)

if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on selection change in popupmenu5.
function popupmenu5_Callback(hObject, eventdata, handles)
PlotQRSsred(handles)


% --- Executes during object creation, after setting all properties.
function popupmenu5_CreateFcn(hObject, eventdata, handles)
% hObject    handle to popupmenu5 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: popupmenu controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on button press in checkbox3.
function checkbox3_Callback(hObject, eventdata, handles)
% hObject    handle to checkbox3 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hint: get(hObject,'Value') returns toggle state of checkbox3



function edit10_Callback(hObject, eventdata, handles)
% hObject    handle to edit10 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% --- Executes during object creation, after setting all properties.
function edit10_CreateFcn(hObject, eventdata, handles)
% hObject    handle to edit10 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on button press in checkbox4.
function checkbox4_Callback(hObject, eventdata, handles)
% hObject    handle to checkbox4 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)


% --- кнопка расчет ---
function pushbutton8_Callback(hObject, eventdata, handles)
% hObject    handle to pushbutton8 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

PlotQRSsred(handles);
load('data_GUI','t','Tqrs')
NT=2;

% --- создание столбца времени для qrs комплесов ---
if exist('Tqrs')==0 % если пременной не существует то создаем столбец времени
    Tqrs=array2table([t'],'VariableNames',{'time'});
end

% включение кнопок
set(handles.pushbutton2,'enable','on') % Добавить
set(handles.pushbutton6,'enable','on') % Проверка определения пиков
set(handles.pushbutton7,'enable','on') % Сравнение разных комплексов

save('data_GUI','NT','Tqrs','-append')
