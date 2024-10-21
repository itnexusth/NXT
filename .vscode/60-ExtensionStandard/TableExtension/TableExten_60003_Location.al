tableextension 60003 "NXT Location" extends Location
{
    fields
    {
        // Customize...Edit By TP as 11-10-2024 ASB2410-0238
        field(60000; "NXT Consignment"; Boolean)
        {
            Caption = 'NXT Consignment';
            DataClassification = ToBeClassified;
        }
        field(60001; "NXT Sell-to Customer No."; Code[20])
        {
            Caption = 'Sell-to Customer No.';
            DataClassification = ToBeClassified;
            TableRelation = Customer;
        }
    }

    var
        myInt: Integer;
}