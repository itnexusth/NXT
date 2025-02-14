report 63014 "NXT Assembly Order"
{
    Caption = 'Assembly Order';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = all;
    RDLCLayout = '.\.vscode\63-Inventory\ReportDesigner\Report_63014_AssemblyOrder.rdl';
    DefaultLayout = RDLC;

    dataset
    {
        dataitem(AssemblyHeader; "Assembly Header")
        {
            column(CompInfo_Name; CompInfo.Name) { }
            column(CompInfo_Picture; CompInfo.Picture) { }
            column(No_Header; "No.") { }
            column(Assemble_to_Order_Header; "Assemble to Order") { }
            column(Item_No_Header; "Item No.") { }
            column(Description_Header; Description) { }
            column(Quantity_Header; Quantity) { }
            column(Quantity_to_Assemble_Header; "Quantity to Assemble") { }
            column(Assembled_Quantity_Header; "Assembled Quantity") { }
            column(Remaining_Quantity_Header; "Remaining Quantity") { }
            column(UOM_Header; "Unit of Measure Code") { }
            column(Due_Date_Header; "Due Date") { }
            column(Starting_Date_Header; "Starting Date") { }
            column(Ending_Date_Header; "Ending Date") { }
            column(Location_Code_Header; "Location Code") { }
            column(Bin_Code_Header; "Bin Code") { }
            column(Shortcut_Dimension_1_Code_Header; "Shortcut Dimension 1 Code") { }
            column(Shortcut_Dimension_2_Code_Header; "Shortcut Dimension 2 Code") { }
            column(ShowCost; ShowCost) { }
            column(AssembleToOrderNo_Header; AssembleToOrderNo) { }
            column(QRCode; QRCode) { }
            column(ShowQR; ShowQR) { }
            column(CaptipnDimension1; CaptipnDimension1) { }
            column(CreateDocBy; CreateDocBy) { }
            column(SplitDate_1; SplitDate[1]) { }
            column(SplitDate_2; SplitDate[2]) { }
            column(SplitDate_3; SplitDate[3]) { }
            column(BWK_Starting_Time; "BWK Starting Time") { }
            column(BWK_Ending_Time; "BWK Ending Time") { }

            dataitem(AssemblyLine; "Assembly Line")
            {
                DataItemLink = "Document Type" = field("Document Type"), "Document No." = field("No.");
                DataItemTableView = sorting("Line No.");

                column(Type_Line; Type) { }
                column(No_Line; "No.") { }
                column(Description_Line; Description) { }
                column(Location_Code_Line; "Location Code") { }
                column(Bin_Code_Line; "Bin Code") { }
                column(Quantity_per_Line; "Quantity per") { }
                column(Quantity_Line; Quantity) { }
                column(Quantity_to_Consume_Line; "Quantity to Consume") { }
                column(UOM_Line; "Unit of Measure Code") { }
                column(Consumed_Quantity_Line; "Consumed Quantity") { }
                column(Remaining_Quantity_Line; "Remaining Quantity") { }
                column(Unit_Cost_Line; "Unit Cost") { }
                column(Cost_Amount_Line; "Cost Amount") { }
            }

            trigger OnAfterGetRecord()
            begin
                Clear(AssembleToOrderNo);
                Clear(CaptipnDimension1);

                AssembletoOrderLink.Reset();
                AssembletoOrderLink.SetRange("Assembly Document Type", AssemblyHeader."Document Type");
                AssembletoOrderLink.SetRange("Assembly Document No.", AssemblyHeader."No.");
                if AssembletoOrderLink.FindFirst() then begin
                    AssembleToOrderNo := AssembletoOrderLink."Document No.";
                end;

                LDocNo := Format("No.");

                if ShowQR then
                    QRCode := FunctionCenter.CreateBarcodeNew(LDocNo);

                GenLedgSetup.Get();
                if GenLedgSetup."Global Dimension 1 Code" <> '' then begin
                    Dimension.Reset();
                    Dimension.SetRange(Code, GenLedgSetup."Global Dimension 1 Code");
                    if Dimension.FindFirst() then begin
                        CaptipnDimension1 := Dimension.Name;
                    end;
                end;

                User.Reset();
                User.SetFilter("User Security ID", '%1', SystemCreatedBy);
                if User.FindFirst() then begin
                    CreateDocBy := User."User Name";
                end;

                NewDate := DT2Date(SystemCreatedAt);
                SplitDate[1] := Format(NewDate, 0, '<Day,2>');
                SplitDate[2] := Format(NewDate, 0, '<Month,2>');
                SplitDate[3] := Format(NewDate, 0, '<Year4>');
            end;
        }
    }

    requestpage
    {
        SaveValues = true;

        // AboutTitle = 'Teaching tip title';
        // AboutText = 'Teaching tip content';

        layout
        {
            area(Content)
            {
                group(Option)
                {
                    field(ShowCost; ShowCost)
                    {
                        ApplicationArea = All;
                    }
                    field(ShowQR; ShowQR)
                    {
                        ApplicationArea = All;
                    }
                }
            }
        }

        trigger OnOpenPage()
        begin
            // ShowCost := false;
            ShowQR := true;
        end;

        // actions
        // {
        //     area(processing)
        //     {
        //         action(LayoutName)
        //         {

        //         }
        //     }
        // }
    }

    trigger OnPreReport()
    begin
        CompInfo.Get();
        CompInfo.CalcFields(Picture);
    end;

    var
        ShowCost: Boolean;
        CompInfo: Record "Company Information";
        AssembleToOrderNo: Code[20];
        AssembletoOrderLink: Record "Assemble-to-Order Link";
        ShowQR: Boolean;
        FunctionCenter: Codeunit "BWK Function Center";
        QRCode, LDocNo : Text;
        CaptipnDimension1: Text;
        GenLedgSetup: Record "General Ledger Setup";
        Dimension: Record Dimension;
        CreateDocBy: Text;
        User: Record User;
        SplitDate: array[3] of Text[20];
        NewDate: Date;
}