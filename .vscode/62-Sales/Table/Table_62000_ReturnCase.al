//Customize BW.WW LEK Wannarat ASB2412-0015 19-12-2024
table 62000 "NXT Return Cases"
{
    DataClassification = ToBeClassified;

    fields
    {
        //Customize BW.WW LEK Wannarat ASB2412-0015 19-12-2024
        field(1; "NXT Code"; Code[20])
        {
            DataClassification = ToBeClassified;
        }
        field(2; "NXT Description"; Text[100])
        {
            DataClassification = ToBeClassified;
        }
        //Customize BW.WW LEK Wannarat ASB2412-0015 19-12-2024
    }

    keys
    {
        key(Key1; "NXT Code")
        {
            Clustered = true;
        }
    }

    fieldgroups
    {
        // Add changes to field groups here
        fieldgroup(DropDown; "NXT Code", "NXT Description")
        {

        }
        fieldgroup(Brick; "NXT Code", "NXT Description")
        {

        }
    }

    var
        myInt: Integer;

    trigger OnInsert()
    begin

    end;

    trigger OnModify()
    begin

    end;

    trigger OnDelete()
    begin

    end;

    trigger OnRename()
    begin

    end;

}
//Customize BW.WW LEK Wannarat ASB2412-0015 19-12-2024