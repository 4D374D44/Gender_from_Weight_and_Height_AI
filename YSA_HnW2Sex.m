clear all
close all
format long
% [num,txt,raw] =xlsread('weight-height.csv');
% raw = raw(2:end,:);
% for i=1:size(raw,1);
%     if strcmp(char((raw(i,1))),'Female');
%         rawn(i) = 1;
%     else
%         rawn(i) = 0;
%     end
%     num(i,1)=num(i,1)* 2.54;
%     num(i,2)=num(i,2)* 0.453592;
% end
% rawn = rawn.';
% data = [rawn num];
% clear('num', 'rawn', 'txt', 'raw');
%load('OutS.mat');
%data =dataN;
data =xlsread('weight-height_Fixed.csv');
[dataRow, dataCol] = size(data);

%reMax = 100;%input('Iterasyon sayisi giriniz');
prompt = {'Girisler hangi sutun','Cikislar hangi sutun','% Test Icin','Ara katmanda kac hucre','Iter. sayisi'};
dlg_title = 'Agi parametreleri';
num_lines = [1 50];
answer = inputdlg(prompt,dlg_title,num_lines);
choice = questdlg('Ag cizilsin mi?','Ag cizmek','Evet','Hayir','Hayir');
in_arr = str2num(answer{1});
in = size(in_arr,2)
out_arr = str2num(answer{2});
out = size(out_arr,2)
mid =str2num(answer{4}); %mid=input('Ara Katmanda Hucre Sayisi');
tstPrcnt= str2num(answer{3});
reMax = str2num(answer{5});
% aIn = input('Girisler hangi sutun')
% aOut = input('Cikislar hangi sutun')
% data_t = [data(1:4000,2:3);data(5001:9000,2:3)];
% tstPrcnt=input('Agi test etmek icin kullanmak istediginiz datalerin yuzdesi giriniz');
tstSize = size(data,1)*tstPrcnt/100;
trnSize = size(data,1)-tstSize;
% data_t = [data(1:trnSize/2,:);data(size(data,1)/2+1:trnSize+tstSize/2,:)];
data = data(randperm(size(data, 1)), :);
data_t = data(1:trnSize,:);
% maxd = max(data_t(:,in_arr(1):in_arr));
% mind = min(data_t(:,2:3));
% deltad= maxd-mind;
% for i=1:in
%     data_t(:,in_arr(i)) = (data_t(:,in_arr(i))-mind(i))/deltad(i);
%     %     data_t(:,in_arr(2)) = (data_t(:,in_arr(2))-mind(2))/deltad(2);
% end
%hid = 1;
%for i=1:hid
wih = (rand(mid,in)*(2/sqrt(in)))-(1/sqrt(in));
woh = (rand(out,mid)*(2/sqrt(mid)))-(1/sqrt(mid));
%end
% wih =[3.199625990073471 -10.894295552091233
%   -2.327675863942786   5.486104786281468
%    4.792866125550718 -12.436351917538715];
% woh =[64.411059259911596  -4.843789868267247  64.124360684879335];

v=0;
lamda = 0.85;
alpha = 0.18;
deltaWp1 = zeros(out,mid);
deltaWp2 = zeros(mid,in);
% deltaWp1 =[0.000092034292166  -0.004597258002348   0.000100251566907];
% deltaWp1 = deltaWp1* 1.0e-03;
% deltaWp2 =[0.001178327668382   0.000837471938221
%    0.001764445491413   0.001764278834658
%    0.001268520230798   0.000901659308154];
% deltaWp2 =deltaWp2 *1.0e-04;
if strcmp(choice,'Evet')
    c=hsv(34);
    c=c(1:32,:);
    tmp = [wih woh.'];
    minH = min(min(tmp));%-18.2815;
    maxH = max(max(tmp));%365.2887;
    figure(1);
    yMax = 40+(mid-1)*40;
    axis equal
    axis([0 yMax+90 0 yMax]);
    for i=0:mid-1
        viscircles([(yMax+100)/2 20+40*i],10,'color','k','LineWidth',2);
        text((yMax+100)/2,20+40*i,num2str(i+3));
        %             viscircles([130 60],10,'color','k','LineWidth',2);
        %             text(130,60,'4');
        %             viscircles([130 100],10,'color','k','LineWidth',2);
        %             text(130,100,'5');
    end
    viscircles([65 yMax/2-20],10,'color','k','LineWidth',2);
    text(65,yMax/2-20,'1');
    viscircles([65 yMax/2+20],10,'color','k','LineWidth',2);
    text(65,yMax/2+20,'2');
    viscircles([yMax+35 yMax/2],10,'color','k','LineWidth',2);
    text(yMax+35,yMax/2,'6');
end
tic
errT=zeros(1,reMax);
for re = 1:reMax
    %     for g = 0:1
    for s = 1:trnSize
        %          for g = 0:1
        %             sg = s+g*4000;
        %v = v+1;
        xs = data_t(s,in_arr).';
        th = wih*xs;
        oh = 1./(1+exp(-th));
        to = woh*oh;
        oo = 1/(1+exp(-to));
        
        err = data_t(s,out_arr)-oo;
        sigma = oo*(1-oo)*err;
        
        for i = 1:mid
            deltaW1(i)= lamda*sigma*oh(i)+alpha*deltaWp1(i);
            
            sigmaM(i) = oh(i)*(1-oh(i))*((woh(i))*sigma);
        end
        
        for i = 1:in
            for j = 1:mid
                deltaW2(j,i)= lamda*sigmaM(j)*xs(i)+alpha*deltaWp2(j,i);
            end
        end
        wih = wih+deltaW2;
        woh = woh+deltaW1;
        deltaWp1 = deltaW1;
        deltaWp2 = deltaW2;
        if s>1
            errT(re) = errT(re)+abs(err);
        end
        %var(v)=err;
        
        %         end
        
        
        %     end
    end
    errT(re)=errT(re)/trnSize;
    if strcmp(choice,'Evet')
        %subplot(1,2,1);
        tmp = [wih woh.'];
        minH = min(min(tmp));
        maxH = max(max(tmp));
        t1=text(20,yMax/2+20,num2str(xs(1)));
        t2=text(20,yMax/2-20,num2str(xs(2)));
        t3=text(yMax+55,yMax/2,num2str(oo));
        for i =0:mid-1
            
            H = (wih(i+1,1)-minH)*(32-1)/(maxH-minH) + 1;
            l1(i+1)=line([75 (yMax+80)/2],[yMax/2+20 20+40*i],'color',c(int8(H),:),'LineWidth',3);
            H = (wih(i+1,2)-minH)*(32-1)/(maxH-minH) + 1;
            l2(i+1)=line([75 (yMax+80)/2],[yMax/2-20 20+40*i],'color',c(int8(H),:),'LineWidth',3);
            
            
        end
        for i =0:mid-1
            %             delete(l3);
            H = (woh(i+1)-minH)*(32-1)/(maxH-minH) + 1;
            l3=line([(yMax+120)/2 yMax+25],[20+40*i yMax/2],'color',c(int8(H),:),'LineWidth',3);
            
        end
        %subplot(1,2,2);
        %plot(errT);
        pause(0.0001);
        if re < 100
            delete(t1);
            delete(t2);
            delete(t3);
            %             delete(11(re));
            %             delete(12(1));
            %             delete(13(1));
            %             delete(11(2));
            %             delete(12(2));
            %             delete(13(2));
            %             delete(11(3));
            %             delete(12(3));
            %             delete(13(3));
        end
    end
    %errT(s)
    %v
    %end
    re
    % %     err
    %plot(var);
    %pause(0.00001);
    
end
plot(errT)
toc

data_c = data(trnSize+1:end,:);
% data_c = [data( trnSize/2+1 :(trnSize+tstSize)/2,:);data(trnSize+tstSize/2+1:end,:)];
% for i=1:in
%     data_c(:,in_arr(i)) = (data_c(:,in_arr(i))-mind(i))/deltad(i);
%     %     data_t(:,in_arr(2)) = (data_t(:,in_arr(2))-mind(2))/deltad(2);
% end
% data_c(:,2) = (data_c(:,2)-mind(1))/deltad(1);
% data_c(:,3) = (data_c(:,3)-mind(2))/deltad(2);
% data_c = data_c(randperm(size(data_c, 1)), :);

v_c=0;
% for g = 0:1
for s = 1:tstSize
    %for g = 0:1
    %         sg = s+g*1000;
    %         v_c = v_c+1;
    xs = data_c(s,in_arr).';
    th = wih*xs;
    oh = 1./(1+exp(-th));
    to = woh*oh;
    oo = 1/(1+exp(-to));
    err = data_c(s,out_arr)-oo;
    var_o(s)=oo;%v_c
    var_c(s)=err;%v_c
    
    %end
    
end
% end
figure(2);
plot(var_c);
xlabel('Sample');
ylabel('Hata');
title('Çikis Hata');
% figure(3);
% plot(var_o);
% figure(4);
% %hold on;
% for i=1:2000
%     if var_o(i) < 0.5
%         var_oA(i) = 0;
%     else
%         var_oA(i) = 1;
%     end
% end
% plot(var_oA,'Color','r')
% xlabel('Sample')
% ylabel('Çikis')
% title('Test Elemenlerin Çikisi')
var_b = 0.5*ones(1,tstSize);
for i=1:tstSize
    if (abs(var_c(i)) <0.5)
        var_b(i) = data_c(i,1);
    end
end
% figure(4);
% plot(var_b);
% xlabel('Sample')
% ylabel('0-1 Çikis')
% title('Test Elemenlerin 0-1 Çikisi')
% a1=var_c(1:1000);
% a2=var_c(1001:end);
% a=sum(a1)/1000;
% b=sum(a2)/1000;
% c=(abs(a)+abs(b))/2;
% c=100*(1-c)

var_bCat = categorical(cellstr(num2str(var_b.')),{'0' '0.5' '1'},{'Erkek' 'Hatali' 'Kadin'});
figure(3);
h=histogram(var_bCat);
accuracy=(h.Values(1)+h.Values(3))/20
prompt = {'Boy','Agirlik'};
dlg_title = 'Yeni Giris testi';
num_lines = [1 50];
answer2 = inputdlg(prompt,dlg_title,num_lines);
xs2(1) = str2num(answer2{1});
xs2(2) = str2num(answer2{2});
xs2 = (xs2-mind)./deltad;
xs2=xs2.';
    th = wih*xs2;
    oh = 1./(1+exp(-th));
    to = woh*oh;
    oo = 1/(1+exp(-to))