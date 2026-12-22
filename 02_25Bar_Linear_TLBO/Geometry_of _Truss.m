SEL_D=input('Type 2 if Problem is 2-Dimentional, 3 in case its 3-Dimentional\n');
E=input('Enter the Number of Element\n');%%%%25;%number of Elements

if SEL_D==3
    for i=1:1000
        e=0.81;
        N(i,1:3)= input('Enter the Node X, Y, and Z location in unit of mm(millimeter) as the [X,Y,Z] format (Enter e to exit/stop)\n');
        if N(i,1:3)==0.81
            N(i,:)=[];
            break;
        end
    end
    [mmm,nnn]=size(N);
    fprintf('Enter 1- If area of all the truss element should be same\nEnter 2- For different area for each truss element\n');
    Sel=input('Enter the choice\n');
    if Sel==1
        Area = input('Enter the Area in mm^2\n');
        A=Area*ones(1,E) ;
    elseif Sel==2
        for i=1:E
            fprintf('Enter the Area of Element in mm^2 %d\n',i);
            A(i)=input('');
        end
    end
    P=zeros(2,E);
    fprintf('Next you have to enter the node 1 and node 2 of each element\n')
    for i=1:E
        P(1,i)=input('Enter the First Node\n');
        P(2,i)=input('Enter the Second Node\n');
    end
%%%P=[1 1 2 1 2 2 2 1 1 3 4 3 6 3  6 4 5 4 3 5  6 6  3 4 5;
   %%%2 4 3 5 6 4 5 3 6 6 5 4 5 10 7 9 8 7 8 10 9 10 7 8 9];%%%%% Node connection using element
%%Example element between node 1,2 or element between 1,4 similarli 2,3 and 1,5 
elseif SEL_D==2
    for i=1:1000
        e=0.81;
        N(i,1:2)= input('Enter the Node X, and Y location in unit of mm(millimeter) as the [X,Y] format (Enter e to exit/stop)\n');
        if N(i,1:1)==0.81
            N(i,:)=[];
            break;
        end
    end
    [mmm,nnn]=size(N);
    fprintf('Enter 1- If area of all the truss element should be same\nEnter 2- For different area for each truss element\n');
    Sel=input('Enter the choice\n');
    if Sel==1
        Area = input('Enter the Area in mm^2\n');
        A=Area*ones(1,E) ;
    elseif Sel==2
        for i=1:E
            fprintf('Enter the Area of Element in mm^2 %d\n',i);
            A(i)=input('');
        end
    end
    P=zeros(2,E);
    fprintf('Next you have to enter the node 1 and node 2 of each element\n')
    for i=1:E
        P(1,i)=input('Enter the First Node\n');
        P(2,i)=input('Enter the Second Node\n');
    end
    
end
