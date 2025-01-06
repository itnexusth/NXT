tableextension 60023 "NXT Purchase Line" extends "Purchase Line"
{
    fields
    {
        // Add changes to table fields here
        field(60000; "NXT Line Amount"; Decimal)
        {
            DataClassification = CustomerContent;
            trigger OnValidate()
            var
            begin
                Rec.TestField(Quantity);
                Rec.Validate("Direct Unit Cost", Rec."NXT Line Amount" / Quantity);
            end;
        }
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