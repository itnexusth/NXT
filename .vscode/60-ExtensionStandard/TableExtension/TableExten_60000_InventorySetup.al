tableextension 60000 "NXT Inventory Setup" extends "Inventory Setup"
{
    fields
    {
        field(60000; "NXT Dissect Order Series"; Code[20])
        {
            Caption = 'NXT Dissect Order Series';
            DataClassification = CustomerContent;
            TableRelation = "No. Series";
        }

        field(60001; "NXT Item Template Name"; Code[10])
        {
            Caption = 'NXT Item Template Name';
            NotBlank = true;
            TableRelation = "Item Journal Template";

            trigger OnValidate()
            begin
                "NXT Item Batch Name" := '';
            end;

        }
        field(60002; "NXT Item Batch Name"; Code[10])
        {
            Caption = 'NXT Item Batch Name';
            NotBlank = true;
            TableRelation = "Item Journal Batch".Name where("Journal Template Name" = field("NXT Item Template Name"));
        }

        field(60003; "NXT Gen. Bus. Posting Group"; Code[20])
        {
            Caption = 'NXT Gen. Bus. Posting Group';
            TableRelation = "Gen. Business Posting Group";
        }

    }
}