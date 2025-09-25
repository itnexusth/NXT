report 62016 "NXT Update Posting Date"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    ProcessingOnly = true;

    dataset
    {
        dataitem("Purchase Line"; "Purchase Line")
        {
            DataItemTableView = SORTING("Document Type", "Document No.") WHERE("BWK Posting Date" = filter(''), "Document Type" = filter(order), Type = filter(<> ''));

            trigger OnAfterGetRecord()
            var
                PurchHeader: Record "Purchase Header";
                PurChaseLine: Record "Purchase Line";
            begin
                PurChaseLine.Reset();
                PurChaseLine := "Purchase Line";
                PurchHeader.Reset();
                PurchHeader.SetFilter("Document Type", '%1', "Document Type");
                PurchHeader.SetFilter("No.", '%1', "Document No.");
                if PurchHeader.FindFirst() then begin
                    PurChaseLine."BWK Posting Date" := PurchHeader."Posting Date";
                    PurChaseLine.Modify;
                end;
            end;
        }
    }

    requestpage
    {
        AboutTitle = 'Teaching tip title';
        AboutText = 'Teaching tip content';
        layout
        {
            area(Content)
            {

            }
        }


    }



    var
        myInt: Integer;
}