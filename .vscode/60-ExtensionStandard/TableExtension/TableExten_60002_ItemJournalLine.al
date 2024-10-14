tableextension 60002 "NXT Item Journal Line" extends "Item Journal Line"
{
    fields
    {
        // Add changes to table fields 
        field(60000; "NXT Yield %"; Decimal)
        {
            Caption = 'NXT Yield %';
            DataClassification = CustomerContent;
            Editable = false;
        }

        field(60001; "NXT Costing Method"; Enum "Costing Method")
        {
            Caption = 'NXT Costing Method';
        }


        //## Modify Standard Field
        modify("Item No.")
        {
            trigger OnAfterValidate()
            var
                lRecItem: Record Item;
            begin
                if lRecItem.Get(Rec."Item No.") then
                    "NXT Costing Method" := lRecItem."Costing Method"
                else
                    clear("NXT Costing Method");
            end;
        }
        //## End Modify Standard Field

    }

    keys
    {
        // Add changes to keys here
    }

    fieldgroups
    {
        // Add changes to field groups here
    }

    var
        myInt: Integer;
}