[num,txt,raw] =xlsread('weight-height.csv');
raw = raw(2:end,:);
for i=1:size(raw,1);
    if strcmp(char((raw(i,1))),'Female');
        rawn(i) = 1;
    else
        rawn(i) = 0;
    end
    num(i,1)=num(i,1)* 2.54;
    num(i,2)=num(i,2)* 0.453592;
end
rawn = rawn.';
data = [rawn num];
clear('num', 'rawn', 'txt', 'raw');
xlswrite('weight-height_Fixed.csv',data);