<#
  ROM Cleaner - window version.

  The same program as Clean-Roms.bat, with buttons instead of a menu. It does
  not repeat any of the rules: it loads Clean-Roms.bat (which must sit next to
  this file) as a library and calls the same functions the menu calls. Their
  text output goes to the Activity panel, and their questions ("Are you sure?
  (y/N)") become pop-up dialogs. Work runs on a background thread, so the
  window stays responsive.

  Start it with RomCleaner.bat (double-click), or:
    powershell -STA -ExecutionPolicy Bypass -File RomCleaner-GUI.ps1
  -Shot <file.png>   draw the window to a picture and exit (for testing)
  -Select <console>  open on this console
  -Core <path>       Clean-Roms.bat to load (default: the one next to this file)
  -AutoRun <a,b,..>  with -Shot: run these actions first, one after another (preview, clean, send, ...)
  -AutoAnswer <y|n>  with -Shot: answer every question with this instead of asking (tests only)
#>
param(
    [string]$Root = $PSScriptRoot,
    [string]$Shot,
    [string]$Select,
    [string]$AutoRun,
    [string]$AutoAnswer,
    [string]$Core            # path of Clean-Roms.bat (default: next to this file)
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase, System.Xaml
# The console window is hidden, so show a startup failure in a box.
trap { [System.Windows.MessageBox]::Show("ROM Cleaner could not start:`n`n$($_.Exception.Message)`n$($_.InvocationInfo.PositionMessage)", 'ROM Cleaner') | Out-Null; break }
if (-not $Root) { $Root = (Get-Location).Path }

$corePath = $Core
if (-not $corePath) { $corePath = Join-Path $Root 'Clean-Roms.bat' }
if (-not (Test-Path -LiteralPath $corePath)) {
    [System.Windows.MessageBox]::Show("Clean-Roms.bat was not found ($corePath).", 'ROM Cleaner') | Out-Null
    return
}
$coreText = [System.IO.File]::ReadAllText($corePath)

# Load the program's functions here too (for the console list and the saved choices).
# Careful: this defines variables named like the program's options ($Console,
# $Region, $Mode, $Top, $Report...), so this file never uses those names.
. ([scriptblock]::Create($coreText)) -Root $Root -Library
$FrontEnd = 'window'   # messages say "use the Update igir button" instead of "press U on the main menu"

# Dark title bar on Windows 10/11.
Add-Type -Namespace RcNative -Name Dwm -MemberDefinition '[System.Runtime.InteropServices.DllImport("dwmapi.dll")] public static extern int DwmSetWindowAttribute(System.IntPtr hwnd, int attr, ref int val, int size);' -ErrorAction SilentlyContinue
function Set-DarkTitleBar {
    param($Win)
    $Win.Add_SourceInitialized({
        try {
            $h = (New-Object System.Windows.Interop.WindowInteropHelper($this)).Handle
            $v = 1
            [void][RcNative.Dwm]::DwmSetWindowAttribute($h, 20, [ref]$v, 4)
        } catch { }
    })
}

# =====================================================================
# Look: one small style sheet
# =====================================================================
$stylesXaml = @'
<SolidColorBrush x:Key="Bg" Color="#11141B"/>
<SolidColorBrush x:Key="Panel" Color="#181C25"/>
<SolidColorBrush x:Key="Panel2" Color="#212634"/>
<SolidColorBrush x:Key="Line" Color="#2C3345"/>
<SolidColorBrush x:Key="Text" Color="#E8EBF2"/>
<SolidColorBrush x:Key="Muted" Color="#8E97AB"/>
<SolidColorBrush x:Key="Accent" Color="#4C8DFF"/>
<SolidColorBrush x:Key="Good" Color="#3DD68C"/>
<SolidColorBrush x:Key="Warn" Color="#F5B84B"/>
<SolidColorBrush x:Key="Bad" Color="#FF6B6B"/>

<Style TargetType="ToolTip">
  <Setter Property="Background" Value="{StaticResource Panel2}"/>
  <Setter Property="Foreground" Value="{StaticResource Text}"/>
  <Setter Property="BorderBrush" Value="{StaticResource Line}"/>
  <Setter Property="Padding" Value="10,7"/>
  <Setter Property="MaxWidth" Value="360"/>
  <Setter Property="ContentTemplate">
    <Setter.Value><DataTemplate><TextBlock Text="{Binding}" TextWrapping="Wrap"/></DataTemplate></Setter.Value>
  </Setter>
</Style>

<Style TargetType="Button">
  <Setter Property="Foreground" Value="{StaticResource Text}"/>
  <Setter Property="Background" Value="{StaticResource Panel2}"/>
  <Setter Property="BorderBrush" Value="{StaticResource Line}"/>
  <Setter Property="Padding" Value="13,8"/>
  <Setter Property="Cursor" Value="Hand"/>
  <Setter Property="Template">
    <Setter.Value>
      <ControlTemplate TargetType="Button">
        <Grid>
          <Border x:Name="b" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="1" CornerRadius="8" Padding="{TemplateBinding Padding}">
            <ContentPresenter HorizontalAlignment="{TemplateBinding HorizontalContentAlignment}" VerticalAlignment="Center"/>
          </Border>
          <Border x:Name="h" Background="White" Opacity="0" CornerRadius="8" IsHitTestVisible="False"/>
        </Grid>
        <ControlTemplate.Triggers>
          <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="h" Property="Opacity" Value="0.08"/></Trigger>
          <Trigger Property="IsPressed" Value="True"><Setter TargetName="h" Property="Opacity" Value="0.16"/></Trigger>
          <Trigger Property="IsEnabled" Value="False"><Setter Property="Opacity" Value="0.38"/><Setter Property="Cursor" Value="Arrow"/></Trigger>
        </ControlTemplate.Triggers>
      </ControlTemplate>
    </Setter.Value>
  </Setter>
</Style>
<Style x:Key="Primary" TargetType="Button" BasedOn="{StaticResource {x:Type Button}}">
  <Setter Property="Background" Value="{StaticResource Accent}"/>
  <Setter Property="BorderBrush" Value="{StaticResource Accent}"/>
  <Setter Property="Foreground" Value="White"/>
  <Setter Property="FontWeight" Value="SemiBold"/>
</Style>
<Style x:Key="Danger" TargetType="Button" BasedOn="{StaticResource {x:Type Button}}">
  <Setter Property="Foreground" Value="{StaticResource Bad}"/>
</Style>
<Style x:Key="Quiet" TargetType="Button" BasedOn="{StaticResource {x:Type Button}}">
  <Setter Property="Background" Value="Transparent"/>
  <Setter Property="BorderBrush" Value="Transparent"/>
  <Setter Property="Foreground" Value="{StaticResource Muted}"/>
  <Setter Property="HorizontalContentAlignment" Value="Left"/>
  <Setter Property="Padding" Value="10,7"/>
</Style>

<Style x:Key="Seg" TargetType="RadioButton">
  <Setter Property="Foreground" Value="{StaticResource Text}"/>
  <Setter Property="Margin" Value="0,0,6,0"/>
  <Setter Property="Cursor" Value="Hand"/>
  <Setter Property="Template">
    <Setter.Value>
      <ControlTemplate TargetType="RadioButton">
        <Grid>
          <Border x:Name="b" Background="{StaticResource Panel2}" BorderBrush="{StaticResource Line}" BorderThickness="1" CornerRadius="8" Padding="12,6">
            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
          </Border>
          <Border x:Name="h" Background="White" Opacity="0" CornerRadius="8" IsHitTestVisible="False"/>
        </Grid>
        <ControlTemplate.Triggers>
          <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="h" Property="Opacity" Value="0.07"/></Trigger>
          <Trigger Property="IsChecked" Value="True">
            <Setter TargetName="b" Property="Background" Value="{StaticResource Accent}"/>
            <Setter TargetName="b" Property="BorderBrush" Value="{StaticResource Accent}"/>
            <Setter Property="Foreground" Value="White"/>
          </Trigger>
          <Trigger Property="IsEnabled" Value="False"><Setter Property="Opacity" Value="0.4"/></Trigger>
        </ControlTemplate.Triggers>
      </ControlTemplate>
    </Setter.Value>
  </Setter>
</Style>

<Style TargetType="CheckBox">
  <Setter Property="Foreground" Value="{StaticResource Text}"/>
  <Setter Property="Cursor" Value="Hand"/>
  <Setter Property="Margin" Value="0,0,22,0"/>
  <Setter Property="Template">
    <Setter.Value>
      <ControlTemplate TargetType="CheckBox">
        <StackPanel Orientation="Horizontal" Background="Transparent">
          <Border x:Name="box" Width="18" Height="18" CornerRadius="5" BorderThickness="1" BorderBrush="{StaticResource Line}" Background="{StaticResource Panel2}" VerticalAlignment="Center">
            <Path x:Name="tick" Data="M3.5,9 L7.5,13 L14.5,5" Stroke="White" StrokeThickness="2" StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round" Visibility="Collapsed"/>
          </Border>
          <ContentPresenter Margin="9,0,0,0" VerticalAlignment="Center"/>
        </StackPanel>
        <ControlTemplate.Triggers>
          <Trigger Property="IsChecked" Value="True">
            <Setter TargetName="box" Property="Background" Value="{StaticResource Accent}"/>
            <Setter TargetName="box" Property="BorderBrush" Value="{StaticResource Accent}"/>
            <Setter TargetName="tick" Property="Visibility" Value="Visible"/>
          </Trigger>
          <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="box" Property="BorderBrush" Value="{StaticResource Accent}"/></Trigger>
          <Trigger Property="IsEnabled" Value="False"><Setter Property="Opacity" Value="0.4"/></Trigger>
        </ControlTemplate.Triggers>
      </ControlTemplate>
    </Setter.Value>
  </Setter>
</Style>

<Style TargetType="TextBox">
  <Setter Property="Foreground" Value="{StaticResource Text}"/>
  <Setter Property="CaretBrush" Value="{StaticResource Text}"/>
  <Setter Property="Template">
    <Setter.Value>
      <ControlTemplate TargetType="TextBox">
        <Border x:Name="b" Background="{StaticResource Panel2}" BorderBrush="{StaticResource Line}" BorderThickness="1" CornerRadius="8" Padding="9,6">
          <ScrollViewer x:Name="PART_ContentHost"/>
        </Border>
        <ControlTemplate.Triggers>
          <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="b" Property="BorderBrush" Value="{StaticResource Accent}"/></Trigger>
        </ControlTemplate.Triggers>
      </ControlTemplate>
    </Setter.Value>
  </Setter>
</Style>

<Style TargetType="ListBoxItem">
  <Setter Property="Foreground" Value="{StaticResource Text}"/>
  <Setter Property="Cursor" Value="Hand"/>
  <Setter Property="Template">
    <Setter.Value>
      <ControlTemplate TargetType="ListBoxItem">
        <Grid Margin="0,0,0,3">
          <Border x:Name="b" Background="Transparent" CornerRadius="9" Padding="12,9,10,9">
            <ContentPresenter/>
          </Border>
          <Border x:Name="bar" Width="3" Height="22" CornerRadius="2" Background="{StaticResource Accent}" HorizontalAlignment="Left" VerticalAlignment="Center" Margin="0" Visibility="Collapsed"/>
        </Grid>
        <ControlTemplate.Triggers>
          <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="Background" Value="#1F2431"/></Trigger>
          <Trigger Property="IsSelected" Value="True">
            <Setter TargetName="b" Property="Background" Value="{StaticResource Panel2}"/>
            <Setter TargetName="bar" Property="Visibility" Value="Visible"/>
          </Trigger>
        </ControlTemplate.Triggers>
      </ControlTemplate>
    </Setter.Value>
  </Setter>
</Style>
<Style TargetType="ListBox">
  <Setter Property="Background" Value="Transparent"/>
  <Setter Property="BorderThickness" Value="0"/>
  <Setter Property="ScrollViewer.HorizontalScrollBarVisibility" Value="Disabled"/>
</Style>

<Style TargetType="ScrollBar">
  <Setter Property="Width" Value="9"/>
  <Setter Property="Background" Value="Transparent"/>
  <Setter Property="Template">
    <Setter.Value>
      <ControlTemplate TargetType="ScrollBar">
        <Grid Background="Transparent">
          <Track x:Name="PART_Track" IsDirectionReversed="True">
            <Track.DecreaseRepeatButton><RepeatButton Command="ScrollBar.PageUpCommand" Opacity="0" Focusable="False"/></Track.DecreaseRepeatButton>
            <Track.IncreaseRepeatButton><RepeatButton Command="ScrollBar.PageDownCommand" Opacity="0" Focusable="False"/></Track.IncreaseRepeatButton>
            <Track.Thumb>
              <Thumb>
                <Thumb.Template>
                  <ControlTemplate TargetType="Thumb"><Border Background="#3A4258" CornerRadius="4" Margin="1,0"/></ControlTemplate>
                </Thumb.Template>
              </Thumb>
            </Track.Thumb>
          </Track>
        </Grid>
      </ControlTemplate>
    </Setter.Value>
  </Setter>
</Style>

<Style TargetType="ProgressBar">
  <Setter Property="Height" Value="3"/>
  <Setter Property="Foreground" Value="{StaticResource Accent}"/>
  <Setter Property="Background" Value="{StaticResource Panel2}"/>
  <Setter Property="BorderThickness" Value="0"/>
</Style>
'@

$windowXaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="ROM Cleaner" Width="1180" Height="800" MinWidth="1000" MinHeight="640"
        WindowStartupLocation="CenterScreen" UseLayoutRounding="True" SnapsToDevicePixels="True"
        FontFamily="Segoe UI" FontSize="13" Foreground="#E8EBF2">
  <Window.Resources>
'@ + $stylesXaml + @'
  </Window.Resources>
  <Window.Background><SolidColorBrush Color="#11141B"/></Window.Background>
  <Grid>
    <Grid.ColumnDefinitions>
      <ColumnDefinition Width="265"/>
      <ColumnDefinition Width="*"/>
    </Grid.ColumnDefinitions>

    <!-- ===== sidebar ===== -->
    <Border Grid.Column="0" Background="{StaticResource Panel}" BorderBrush="{StaticResource Line}" BorderThickness="0,0,1,0">
      <Grid Margin="16,18,16,16">
        <Grid.RowDefinitions>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="*"/>
          <RowDefinition Height="Auto"/>
          <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>
        <StackPanel Grid.Row="0" Margin="4,0,0,20">
          <TextBlock Text="ROM Cleaner" FontSize="22" FontWeight="SemiBold" Foreground="{StaticResource Text}"/>
          <TextBlock Text="USA games, newest version" Foreground="{StaticResource Muted}" Margin="0,2,0,0"/>
        </StackPanel>
        <TextBlock Grid.Row="1" Text="CONSOLES" FontSize="11" FontWeight="SemiBold" Foreground="{StaticResource Muted}" Margin="6,0,0,8"/>
        <ListBox x:Name="ConsoleList" Grid.Row="2"/>
        <Button x:Name="AddConsole" Grid.Row="3" Content="+  Add a console" Margin="0,8,0,12" HorizontalContentAlignment="Center"
                ToolTip="Get the game list (DAT) for a console that is not in this list yet."/>
        <StackPanel Grid.Row="4">
          <Border Height="1" Background="{StaticResource Line}" Margin="0,0,0,10"/>
          <Button x:Name="BtnDoctor" Style="{StaticResource Quiet}" Content="Health check" ToolTip="igir, compression tools, qBittorrent, free space, how old your DATs are."/>
          <Button x:Name="BtnSetup" Style="{StaticResource Quiet}" Content="Setup" ToolTip="Find EmuDeck's roms folder and make one folder here per console."/>
          <Button x:Name="BtnInstall" Style="{StaticResource Quiet}" Content="Install EmuDeck / qBittorrent" ToolTip="Download and install them from their official GitHub releases (asks first)."/>
          <Button x:Name="BtnIgir" Style="{StaticResource Quiet}" Content="Update igir" ToolTip="Get the newest igir from GitHub."/>
        </StackPanel>
      </Grid>
    </Border>

    <!-- ===== main ===== -->
    <Grid Grid.Column="1" Margin="28,22,28,14">
      <Grid.RowDefinitions>
        <RowDefinition Height="Auto"/>
        <RowDefinition Height="Auto"/>
        <RowDefinition Height="Auto"/>
        <RowDefinition Height="*"/>
        <RowDefinition Height="Auto"/>
      </Grid.RowDefinitions>

      <!-- header -->
      <Grid Grid.Row="0" Margin="0,0,0,16">
        <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
        <StackPanel>
          <TextBlock x:Name="ConsoleTitle" Text="Pick a console" FontSize="28" FontWeight="SemiBold" Foreground="{StaticResource Text}"/>
          <WrapPanel x:Name="Chips" Margin="0,10,0,0"/>
        </StackPanel>
        <StackPanel Grid.Column="1" Orientation="Horizontal" VerticalAlignment="Top">
          <Button x:Name="BtnOpen" Content="Open folder" Margin="0,0,8,0" ToolTip="Open this console's raw download folder."/>
          <Button x:Name="BtnDat" Content="Get / update DAT" ToolTip="Get this console's game list from DAT-o-MATIC or Redump."/>
        </StackPanel>
      </Grid>

      <!-- which games -->
      <Border Grid.Row="1" Background="{StaticResource Panel}" BorderBrush="{StaticResource Line}" BorderThickness="1" CornerRadius="12" Padding="20,16" Margin="0,0,0,14">
        <Grid>
          <Grid.ColumnDefinitions><ColumnDefinition Width="3*"/><ColumnDefinition Width="2*"/></Grid.ColumnDefinitions>
          <StackPanel Grid.Column="0" Margin="0,0,24,0">
            <TextBlock Text="WHICH GAMES" FontSize="11" FontWeight="SemiBold" Foreground="{StaticResource Muted}" Margin="0,0,0,10"/>
            <WrapPanel x:Name="RegionPanel" Margin="0,0,0,12">
              <RadioButton x:Name="Reg1" Style="{StaticResource Seg}" GroupName="reg" Content="USA + World" Tag="USA,WORLD"/>
              <RadioButton x:Name="Reg2" Style="{StaticResource Seg}" GroupName="reg" Content="USA only" Tag="USA"/>
              <RadioButton x:Name="Reg3" Style="{StaticResource Seg}" GroupName="reg" Content="+ Europe" Tag="USA,WORLD,EUR"/>
              <RadioButton x:Name="Reg4" Style="{StaticResource Seg}" GroupName="reg" Content="+ Europe, Japan" Tag="USA,WORLD,EUR,JPN"/>
            </WrapPanel>
            <WrapPanel Margin="0,0,0,12">
              <CheckBox x:Name="ChkUnl" Content="Keep unlicensed" ToolTip="Games made without Nintendo's (or the platform's) licence."/>
              <CheckBox x:Name="ChkAft" Content="Keep aftermarket" ToolTip="Games released after the console's life, mostly by hobbyists."/>
            </WrapPanel>
            <StackPanel Orientation="Horizontal">
              <TextBlock Text="Only the most popular" VerticalAlignment="Center" Margin="0,0,10,0"/>
              <TextBox x:Name="TxtTop" Width="64" HorizontalContentAlignment="Center" ToolTip="Uses LaunchBox ratings. 0 means every game."/>
              <TextBlock Text="0 = every game" Foreground="{StaticResource Muted}" VerticalAlignment="Center" Margin="10,0,0,0"/>
            </StackPanel>
          </StackPanel>
          <StackPanel Grid.Column="1" Margin="24,0,0,0">
            <TextBlock Text="HOW TO CLEAN" FontSize="11" FontWeight="SemiBold" Foreground="{StaticResource Muted}" Margin="0,0,0,10"/>
            <WrapPanel x:Name="ModePanel" Margin="0,0,0,12">
              <RadioButton x:Name="ModeCopy" Style="{StaticResource Seg}" GroupName="mode" Content="Copy" Tag="copy" ToolTip="Your raw download is left untouched."/>
              <RadioButton x:Name="ModeMove" Style="{StaticResource Seg}" GroupName="mode" Content="Move" Tag="move" ToolTip="Takes the games out of the raw folder (saves space)."/>
              <RadioButton x:Name="ModeLink" Style="{StaticResource Seg}" GroupName="mode" Content="Link" Tag="link" ToolTip="Almost no extra space; games stay zipped, and renamed zips are skipped."/>
            </WrapPanel>
            <WrapPanel>
              <CheckBox x:Name="ChkExtract" Content="Unzip games" ToolTip="Disc consoles need this ON: emulators and EmuDeck's Compression Tool want plain files."/>
              <CheckBox x:Name="ChkReport" Content="Save a report" ToolTip="Writes the games and sizes into the _reports folder."/>
            </WrapPanel>
          </StackPanel>
        </Grid>
      </Border>

      <!-- steps -->
      <WrapPanel Grid.Row="2" x:Name="Steps" Margin="0,0,0,14">
        <Button x:Name="ActTorrent" Tag="torrent" Margin="0,0,7,8" Content="1  Get from torrent"
                ToolTip="Ticks these games in qBittorrent, downloads them, waits until they arrive, then removes the torrent from qBittorrent's list (the files stay)."/>
        <Button x:Name="ActPreview" Tag="preview" Margin="0,0,7,8" Content="2  Preview"
                ToolTip="Checks these games against your files and tells you the space needed. Changes NOTHING."/>
        <Button x:Name="ActClean" Tag="clean" Margin="0,0,7,8" Content="3  Clean" Style="{StaticResource Primary}"
                ToolTip="Makes the clean set in _clean (copy, move or link, as chosen above). Asks first."/>
        <Button x:Name="ActCompress" Tag="compress" Margin="0,0,7,8" Content="4  Compress"
                ToolTip="Disc games only: shrinks them with EmuDeck's own tools. Asks first."/>
        <Button x:Name="ActSend" Tag="send" Margin="0,0,7,8" Content="5  Send to EmuDeck"
                ToolTip="Moves the clean set into EmuDeck's roms folder (skips games already there). Asks first."/>
        <Button x:Name="ActCheck" Tag="check" Margin="0,0,7,8" Content="6  Check EmuDeck"
                ToolTip="Report on EmuDeck's folder: download folders, the same game twice, names not in the DAT. Changes nothing."/>
        <Button x:Name="ActClear" Tag="clear" Margin="0,0,7,8" Content="7  Clear leftovers" Style="{StaticResource Danger}"
                ToolTip="After sending: deletes the raw download and duplicates for good. Asks first."/>
      </WrapPanel>

      <!-- activity -->
      <Border Grid.Row="3" Background="#0D1016" BorderBrush="{StaticResource Line}" BorderThickness="1" CornerRadius="12">
        <Grid>
          <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/></Grid.RowDefinitions>
          <Grid Margin="16,10,10,6">
            <TextBlock Text="ACTIVITY" FontSize="11" FontWeight="SemiBold" Foreground="{StaticResource Muted}" VerticalAlignment="Center"/>
            <StackPanel Orientation="Horizontal" HorizontalAlignment="Right">
              <Button x:Name="BtnStop" Style="{StaticResource Danger}" Content="Stop" Padding="12,4" Visibility="Collapsed" Margin="0,0,6,0"/>
              <Button x:Name="BtnClearLog" Style="{StaticResource Quiet}" Content="Clear" Padding="10,4"/>
            </StackPanel>
          </Grid>
          <RichTextBox x:Name="Log" Grid.Row="1" IsReadOnly="True" Background="Transparent" BorderThickness="0" Foreground="#C5CAD6"
                       FontFamily="Cascadia Mono, Consolas" FontSize="12.5" Padding="12,0,8,10" VerticalScrollBarVisibility="Auto" IsDocumentEnabled="False">
            <RichTextBox.Document><FlowDocument/></RichTextBox.Document>
          </RichTextBox>
        </Grid>
      </Border>

      <!-- status -->
      <Grid Grid.Row="4" Margin="0,10,0,0" Height="22">
        <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="220"/></Grid.ColumnDefinitions>
        <TextBlock x:Name="StatusText" Text="Ready" Foreground="{StaticResource Muted}" VerticalAlignment="Center"/>
        <ProgressBar x:Name="Busy" Grid.Column="1" IsIndeterminate="True" Visibility="Hidden" VerticalAlignment="Center"/>
      </Grid>
    </Grid>
  </Grid>
</Window>
'@

$dialogXaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="ROM Cleaner" SizeToContent="Height" Width="520" ResizeMode="NoResize" ShowInTaskbar="False"
        WindowStartupLocation="CenterOwner" UseLayoutRounding="True" FontFamily="Segoe UI" FontSize="13.5" Foreground="#E8EBF2">
  <Window.Resources>
'@ + $stylesXaml + @'
  </Window.Resources>
  <Window.Background><SolidColorBrush Color="#181C25"/></Window.Background>
  <StackPanel Margin="26,24,26,22">
    <TextBlock x:Name="Msg" TextWrapping="Wrap" Foreground="{StaticResource Text}" LineHeight="21"/>
    <TextBox x:Name="Input" Margin="0,16,0,0" Visibility="Collapsed"/>
    <StackPanel x:Name="Buttons" Orientation="Horizontal" HorizontalAlignment="Right" Margin="0,22,0,0"/>
  </StackPanel>
</Window>
'@

$window = [System.Windows.Markup.XamlReader]::Parse($windowXaml)
$window.Title = "ROM Cleaner $AppVersion"
Set-DarkTitleBar $window
$names = 'ConsoleList', 'AddConsole', 'BtnDoctor', 'BtnSetup', 'BtnInstall', 'BtnIgir', 'ConsoleTitle', 'Chips', 'BtnOpen', 'BtnDat',
    'Reg1', 'Reg2', 'Reg3', 'Reg4', 'ChkUnl', 'ChkAft', 'TxtTop', 'ModeCopy', 'ModeMove', 'ModeLink', 'ChkExtract', 'ChkReport',
    'ActTorrent', 'ActPreview', 'ActClean', 'ActCompress', 'ActSend', 'ActCheck', 'ActClear', 'Steps', 'Log', 'BtnStop', 'BtnClearLog', 'StatusText', 'Busy'
$ctl = @{}
foreach ($n in $names) { $ctl[$n] = $window.FindName($n) }

# =====================================================================
# State shared with the background worker
# =====================================================================
$sync = [hashtable]::Synchronized(@{
    Q      = New-Object 'System.Collections.Concurrent.ConcurrentQueue[object]'
    Cancel = $false
})
$ui = @{ Current = $null; Loading = $false; Busy = $false; InDialog = $false; Rows = @(); Worker = $null; Ps = $null }

# =====================================================================
# Activity log
# =====================================================================
$colors = @{
    Cyan = '#5CC8FF'; DarkCyan = '#3E9CC4'; Yellow = '#F5B84B'; DarkYellow = '#C99A3A'; Red = '#FF6B6B'; DarkRed = '#C94F4F'
    Green = '#3DD68C'; DarkGreen = '#2FA46C'; Gray = '#C5CAD6'; DarkGray = '#6F7890'; White = '#FFFFFF'; Magenta = '#D58CFF'
    DarkMagenta = '#A56CCF'; Blue = '#6FA2FF'; DarkBlue = '#4C74C9'; Black = '#888888'
}
$brushCache = @{}
function Get-LogBrush {
    param([string]$Name)
    if (-not $Name -or -not $colors.ContainsKey($Name)) { $Name = 'Gray' }
    if (-not $brushCache.ContainsKey($Name)) {
        $b = New-Object System.Windows.Media.SolidColorBrush ([System.Windows.Media.ColorConverter]::ConvertFromString($colors[$Name]))
        $b.Freeze(); $brushCache[$Name] = $b
    }
    return $brushCache[$Name]
}

function Add-Log {
    param([string]$Text, [string]$Color = 'Gray', [bool]$NoNewline = $false)
    $t = [regex]::Replace($Text, '\x1b\[[0-9;?]*[A-Za-z]', '')
    $t = $t -replace "`r", ''
    $doc = $ctl.Log.Document
    $brush = Get-LogBrush $Color
    $run = New-Object System.Windows.Documents.Run $t
    $run.Foreground = $brush
    $last = $doc.Blocks.LastBlock
    if ($script:logOpen -and $last) { $last.Inlines.Add($run) }
    else {
        $p = New-Object System.Windows.Documents.Paragraph
        $p.Margin = New-Object System.Windows.Thickness 0
        $p.LineHeight = 18
        $p.Inlines.Add($run)
        $doc.Blocks.Add($p)
    }
    $script:logOpen = $NoNewline
    while ($doc.Blocks.Count -gt 6000) { $doc.Blocks.Remove($doc.Blocks.FirstBlock) }
}

# =====================================================================
# Questions from the program ("Are you sure? (y/N)") as dialogs
# =====================================================================
function Show-Dialog {
    param([string]$Message, [string[]]$Buttons, [string]$Default, [switch]$AskText)
    $dlg = [System.Windows.Markup.XamlReader]::Parse($dialogXaml)
    Set-DarkTitleBar $dlg
    $dlg.Owner = $window
    $msg = $dlg.FindName('Msg'); $msg.Text = $Message
    $txt = $dlg.FindName('Input')
    $panel = $dlg.FindName('Buttons')
    $ui.DlgAnswer = ''
    if ($AskText) { $txt.Visibility = 'Visible' }
    foreach ($b in $Buttons) {
        $btn = New-Object System.Windows.Controls.Button
        $btn.Content = $b
        $btn.MinWidth = 84
        $btn.Margin = New-Object System.Windows.Thickness 8, 0, 0, 0
        $btn.Tag = $b
        if ($b -eq $Default) { $btn.Style = $dlg.FindResource('Primary'); $btn.IsDefault = $true }
        $btn.Add_Click({ $ui.DlgAnswer = [string]$this.Tag; $dlg.Close() }.GetNewClosure())
        [void]$panel.Children.Add($btn)
    }
    if ($AskText) { $dlg.Add_ContentRendered({ $txt.Focus() | Out-Null }.GetNewClosure()) }
    [void]$dlg.ShowDialog()
    if ($AskText) { return @{ Button = $ui.DlgAnswer; Text = $txt.Text } }
    return @{ Button = $ui.DlgAnswer; Text = '' }
}

# What the program asked with Read-Host -> what to answer.
function Get-Answer {
    param([string]$Prompt)
    if ($Shot -and $AutoAnswer) { Add-Log "  [test] $Prompt -> $AutoAnswer" 'DarkMagenta'; return $AutoAnswer }
    $ui.InDialog = $true
    try {
        $yn = [regex]::Match($Prompt, '\s*\((?<d>[Yy]/[Nn])\)\s*:?\s*$')
        if ($yn.Success) {
            $text = $Prompt.Substring(0, $yn.Index).Trim()
            $defaultYes = ($yn.Groups['d'].Value -ceq 'Y/n')
            $r = Show-Dialog -Message $text -Buttons @('No', 'Yes') -Default $(if ($defaultYes) { 'Yes' } else { 'No' })
            if ($r.Button -eq 'Yes') { return 'y' }
            if ($r.Button -eq 'No') { return 'n' }
            return $(if ($defaultYes) { 'y' } else { 'n' })   # window closed: take the default
        }
        if ($Prompt -match '^\s*Press Enter') {
            $null = Show-Dialog -Message ($Prompt -replace '^\s*Press Enter', 'Click OK') -Buttons @('OK') -Default 'OK'
            return ''
        }
        $wording = $Prompt -replace '\(or press Enter to ([^)]*)\)', '(or leave it empty to $1)' -replace 'press Enter', 'leave it empty'
        $r = Show-Dialog -Message $wording -Buttons @('Cancel', 'OK') -Default 'OK' -AskText
        if ($r.Button -eq 'OK') { return $r.Text }
        return ''
    }
    finally { $ui.InDialog = $false }
}

# =====================================================================
# Background worker: runs one action with the program's own functions
# =====================================================================
$workerScript = @'
param($Sync, $CoreText, $Root, $Action, $ConsoleName)

# Where the program's text and questions go: to the window.
function Write-Host {
    [CmdletBinding(PositionalBinding = $false)]
    param([Parameter(Position = 0, ValueFromRemainingArguments = $true)][object[]]$Object, [object]$ForegroundColor, [object]$BackgroundColor, [switch]$NoNewline, [object]$Separator = ' ')
    $t = (@($Object | ForEach-Object { "$_" }) -join "$Separator")
    $Sync.Q.Enqueue(@{ Kind = 'log'; Text = $t; Color = "$ForegroundColor"; NoNewline = [bool]$NoNewline })
}
function Read-Host {
    param([Parameter(Position = 0)][string]$Prompt, [switch]$AsSecureString)
    $req = @{ Kind = 'ask'; Prompt = $Prompt; Answer = ''; Done = (New-Object System.Threading.ManualResetEvent $false) }
    $Sync.Q.Enqueue($req)
    [void]$req.Done.WaitOne()
    return [string]$req.Answer
}

try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch { }   # igir prints UTF-8

. ([scriptblock]::Create($CoreText)) -Root $Root -Library
$FrontEnd = 'window'

# Things that only make sense in a console window.
function Clear-Host {}
function Show-Header {}
function Wait-Enter {}
function Clear-KeyBuffer {}
function Set-ConsoleFocus {}
function Test-EscapePressed { return [bool]$Sync.Cancel }

try {
    & {
        switch ($Action) {
            'torrent' {
                $range = Get-RangeArgs $ConsoleName (Get-ConsoleSettings $ConsoleName)
                $job = Invoke-TorrentPick @range
                if ($job) { $null = Wait-ForTorrent $job }
            }
            'preview' {
                $range = Get-RangeArgs $ConsoleName (Get-ConsoleSettings $ConsoleName)
                $range['Root'] = $Root
                Invoke-Clean @range -Preview
            }
            'clean' {
                $s = Get-ConsoleSettings $ConsoleName
                $range = Get-RangeArgs $ConsoleName $s
                $range['Root'] = $Root
                Invoke-Clean @range -Mode $s.Mode -Extract:([bool]$s.Extract -and $s.Mode -ne 'link')
            }
            'compress' { Invoke-Compress -Console $ConsoleName }
            'send'     { Invoke-SendToEmuDeck -Console $ConsoleName }
            'check'    { Invoke-CheckRoms -Console $ConsoleName }
            'clear'    { Invoke-ClearLeftovers -Console $ConsoleName }
            'getdat'   {
                if ($RedumpSources.ContainsKey($ConsoleName)) { Write-Host ('{0}: {1}' -f $ConsoleName, (Invoke-GetRedumpDat $ConsoleName)) }
                else { Invoke-GetDat -Console $ConsoleName }
            }
            'asktest'    { $a = Read-Host 'Move 33 games out of the raw folder and into _clean? This cannot be undone. (y/N)'; Write-Host "You answered: '$a'"; $b = Read-Host 'Press Enter once it is closed'; Write-Host 'continued' }
            'doctor'     { Invoke-Doctor }
            'setup'      { Invoke-Setup }
            'install'    { Invoke-InstallTools }
            'updateigir' { Invoke-UpdateIgir }
        }
    } | ForEach-Object {
        # what programs like igir print: no colour codes, no empty spinner lines
        $line = [regex]::Replace("$_", '\x1b\[[0-9;?]*[A-Za-z]', '').TrimEnd()
        if ($line.Trim()) { $Sync.Q.Enqueue(@{ Kind = 'log'; Text = $line; Color = 'DarkGray'; NoNewline = $false }) }
    }
}
catch {
    $Sync.Q.Enqueue(@{ Kind = 'log'; Text = ''; Color = 'Gray'; NoNewline = $false })
    $Sync.Q.Enqueue(@{ Kind = 'log'; Text = "Problem: $($_.Exception.Message)"; Color = 'Red'; NoNewline = $false })
}
finally {
    $Sync.Q.Enqueue(@{ Kind = 'done' })
}
'@

$actionTitles = @{
    torrent = 'Get from torrent'; preview = 'Preview'; clean = 'Clean'; compress = 'Compress'; send = 'Send to EmuDeck'
    check = 'Check EmuDeck'; clear = 'Clear leftovers'; getdat = 'Get / update DAT'; doctor = 'Health check'
    asktest = 'Question test'; setup = 'Setup'; install = 'Install EmuDeck / qBittorrent'; updateigir = 'Update igir'
}

function Set-UiBusy {
    param([bool]$On, [string]$Text)
    $ui.Busy = $On
    $ctl.Busy.Visibility = $(if ($On) { 'Visible' } else { 'Hidden' })
    $ctl.BtnStop.Visibility = $(if ($On) { 'Visible' } else { 'Collapsed' })
    $ctl.StatusText.Text = $Text
    foreach ($n in 'ActTorrent', 'ActPreview', 'ActClean', 'ActCompress', 'ActSend', 'ActCheck', 'ActClear', 'BtnDat', 'AddConsole', 'BtnDoctor', 'BtnSetup', 'BtnInstall', 'BtnIgir') {
        $ctl[$n].IsEnabled = -not $On
    }
    if (-not $On) { Update-ActionButtons }
    $ctl.ConsoleList.IsEnabled = -not $On
}

function Start-GuiAction {
    param([string]$Action, [string]$ConsoleName)
    if ($ui.Busy) { return }
    if (-not $ConsoleName) { $ConsoleName = $ui.Current }
    $title = $actionTitles[$Action]
    $heading = $title
    if ($ConsoleName -and $Action -notin 'doctor', 'setup', 'install', 'updateigir') { $heading = "$title  -  $ConsoleName" }

    if ($Action -in 'torrent', 'preview', 'clean') { Save-UiSettings }
    $sync.Cancel = $false
    $script:logOpen = $false
    if ($ctl.Log.Document.Blocks.Count -gt 0) { Add-Log '' }
    Add-Log ('=' * 3 + " $heading " + '=' * 3) 'Cyan'
    Set-UiBusy $true "$title ..."

    $rs = [runspacefactory]::CreateRunspace()
    $rs.ApartmentState = 'MTA'
    $rs.Open()
    $ps = [powershell]::Create()
    $ps.Runspace = $rs
    [void]$ps.AddScript($workerScript).AddParameters(@{ Sync = $sync; CoreText = $coreText; Root = $Root; Action = $Action; ConsoleName = $ConsoleName })
    $ui.Ps = $ps
    $ui.Worker = $ps.BeginInvoke()
}

function Stop-GuiAction {
    $sync.Cancel = $true
    $ctl.StatusText.Text = 'Stopping ...'
    # Programs we started (igir, chdman...) are children of this process.
    try {
        Get-CimInstance Win32_Process -Filter "ParentProcessId=$PID" -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -ne 'conhost.exe' } |
            ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
    } catch { }
}

# =====================================================================
# Console list and the selected console's view
# =====================================================================
# Counting files (a raw download can be thousands) and checking BIOS files takes a
# while, so it runs on a background thread and the list fills in when it is done.
$rowsScript = @'
param($CoreText, $Root)
. ([scriptblock]::Create($CoreText)) -Root $Root -Library
$FrontEnd = 'window'
$datsRoot = Join-Path $Root '_dats'
if (-not (Test-Path -LiteralPath $datsRoot)) { return }
$roms = Get-RomsDir
foreach ($d in (Get-ChildItem -LiteralPath $datsRoot -Directory | Sort-Object Name)) {
    if (-not (Test-DatReady $d.Name)) { continue }
    $c = $d.Name
    $emu = 0
    $emuDir = Join-Path $roms $c
    if (Test-Path -LiteralPath $emuDir) {
        try { $emu = @([System.IO.Directory]::EnumerateFiles($emuDir, '*', 'AllDirectories') | Where-Object { $_ -notmatch '\.(torrent|txt)$' }).Count } catch { }
    }
    [pscustomobject]@{
        Name    = $c
        Raw     = (Get-FileCount (Join-Path $Root $c))
        Clean   = (Get-FileCount (Join-Path (Join-Path $Root '_clean') $c))
        Emu     = $emu
        Bios    = (Get-BiosSummary $c)
        Torrent = (Find-ConsoleTorrent $c -Quiet)
    }
}
'@

function Request-Refresh {
    if ($ui.RowsPs) { $ui.RefreshAgain = $true; return }
    $rs = [runspacefactory]::CreateRunspace()
    $rs.ApartmentState = 'MTA'
    $rs.Open()
    $ps = [powershell]::Create()
    $ps.Runspace = $rs
    [void]$ps.AddScript($rowsScript).AddParameters(@{ CoreText = $coreText; Root = $Root })
    $ui.RowsPs = $ps
    $ui.RowsHandle = $ps.BeginInvoke()
}

# Called from the timer: when the background count is finished, show it.
function Complete-Refresh {
    if (-not $ui.RowsPs -or -not $ui.RowsHandle.IsCompleted) { return }
    $rows = @()
    try { $rows = @($ui.RowsPs.EndInvoke($ui.RowsHandle)) } catch { Add-Log "Could not read the console list: $($_.Exception.Message)" 'Red' }
    try { $ui.RowsPs.Runspace.Close(); $ui.RowsPs.Dispose() } catch { }
    $ui.RowsPs = $null; $ui.RowsHandle = $null
    $ui.Rows = $rows
    Update-ConsoleList
    if ($ui.PendingSelect) {
        foreach ($i in $ctl.ConsoleList.Items) { if ($i.Tag -eq $ui.PendingSelect) { $i.IsSelected = $true } }
        $ui.PendingSelect = $null
    }
    Update-ConsoleView
    if ($ui.AutoPending) {
        $ui.AutoQueue = [System.Collections.Queue]::new(@($ui.AutoPending -split ','))
        $ui.AutoPending = $null
        Start-GuiAction ([string]$ui.AutoQueue.Dequeue())
    }
    $ctl.StatusText.Text = $(if ($ui.Busy) { $ctl.StatusText.Text } else { 'Ready' })
    if ($ui.RefreshAgain) { $ui.RefreshAgain = $false; Request-Refresh }
}

function New-Brush { param([string]$Hex) $b = New-Object System.Windows.Media.SolidColorBrush ([System.Windows.Media.ColorConverter]::ConvertFromString($Hex)); $b.Freeze(); return $b }

function Update-ConsoleList {
    $list = $ctl.ConsoleList
    $keep = $ui.Current
    $ui.Loading = $true
    $list.Items.Clear()
    foreach ($r in $ui.Rows) {
        $item = New-Object System.Windows.Controls.ListBoxItem
        $item.Tag = $r.Name
        $sp = New-Object System.Windows.Controls.StackPanel
        $top = New-Object System.Windows.Controls.DockPanel
        $name = New-Object System.Windows.Controls.TextBlock
        $name.Text = $r.Name.ToUpper(); $name.FontWeight = 'SemiBold'; $name.FontSize = 14
        [void]$top.Children.Add($name)
        if ($r.Bios -eq 'MISSING') {
            $warn = New-Object System.Windows.Controls.TextBlock
            $warn.Text = 'BIOS missing'; $warn.FontSize = 11; $warn.Foreground = (New-Brush '#F5B84B'); $warn.VerticalAlignment = 'Center'
            [System.Windows.Controls.DockPanel]::SetDock($warn, 'Right')
            $top.Children.Insert(0, $warn)
        }
        $sub = New-Object System.Windows.Controls.TextBlock
        $sub.Text = "raw $($r.Raw)   clean $($r.Clean)   EmuDeck $($r.Emu)"
        $sub.FontSize = 11.5; $sub.Foreground = (New-Brush '#8E97AB'); $sub.Margin = New-Object System.Windows.Thickness 0, 2, 0, 0
        [void]$sp.Children.Add($top); [void]$sp.Children.Add($sub)
        $item.Content = $sp
        [void]$list.Items.Add($item)
        if ($r.Name -eq $keep) { $item.IsSelected = $true }
    }
    $ui.Loading = $false
}

function Add-Chip {
    param([string]$Text, [string]$Kind = 'info')
    $fg = '#C5CAD6'; $bg = '#212634'
    if ($Kind -eq 'good') { $fg = '#3DD68C'; $bg = '#16301F' }
    elseif ($Kind -eq 'warn') { $fg = '#F5B84B'; $bg = '#33290F' }
    elseif ($Kind -eq 'muted') { $fg = '#8E97AB' }
    $b = New-Object System.Windows.Controls.Border
    $b.Background = (New-Brush $bg); $b.CornerRadius = New-Object System.Windows.CornerRadius 11
    $b.Padding = New-Object System.Windows.Thickness 10, 3, 10, 4; $b.Margin = New-Object System.Windows.Thickness 0, 0, 8, 6
    $t = New-Object System.Windows.Controls.TextBlock
    $t.Text = $Text; $t.FontSize = 12; $t.Foreground = (New-Brush $fg)
    $b.Child = $t
    [void]$ctl.Chips.Children.Add($b)
}

function Update-ActionButtons {
    $c = $ui.Current
    $has = [bool]$c
    foreach ($n in 'ActTorrent', 'ActPreview', 'ActClean', 'ActCompress', 'ActSend', 'ActCheck', 'ActClear', 'BtnDat', 'BtnOpen') { $ctl[$n].IsEnabled = $has }
    if (-not $has) { return }
    $kind = Get-CompressKind $c
    $ctl.ActCompress.IsEnabled = [bool]$kind
    if ($kind) { $ctl.ActCompress.Content = "4  Compress to .$($kind.ToUpper())" } else { $ctl.ActCompress.Content = '4  Compress' }
    $ctl.ActCompress.ToolTip = $(if ($kind) { "Shrinks the disc games to .$kind with EmuDeck's own tools. Asks first." } else { 'Only disc games get compressed.' })
    $row = $ui.Rows | Where-Object { $_.Name -eq $c } | Select-Object -First 1
    $torrent = $(if ($row) { $row.Torrent } else { $null })
    $ctl.ActTorrent.IsEnabled = [bool]$torrent
    if (-not $torrent) { $ctl.ActTorrent.ToolTip = "No .torrent for $c in $(Join-Path (Get-RomsDir) $c). Put it there to use this, or place a raw download in the $c folder yourself." }
}

function Update-ConsoleView {
    $c = $ui.Current
    $ctl.Chips.Children.Clear()
    if (-not $c) { $ctl.ConsoleTitle.Text = 'Pick a console'; Update-ActionButtons; return }
    $ctl.ConsoleTitle.Text = $c.ToUpper()
    $row = $ui.Rows | Where-Object { $_.Name -eq $c } | Select-Object -First 1
    if (-not $row) { Update-ActionButtons; return }   # the counts are still being read
    $torrent = $row.Torrent
    Add-Chip "raw download: $($row.Raw) files" $(if ($row.Raw -gt 0) { 'info' } else { 'muted' })
    Add-Chip "clean set: $($row.Clean) files" $(if ($row.Clean -gt 0) { 'info' } else { 'muted' })
    Add-Chip "EmuDeck: $($row.Emu) files" $(if ($row.Emu -gt 0) { 'good' } else { 'muted' })
    if ($torrent) { Add-Chip ('torrent: ' + (Split-Path $torrent -Leaf)) 'info' } else { Add-Chip 'no torrent' 'muted' }
    $bios = $row.Bios
    if ($bios -eq 'MISSING') { Add-Chip 'BIOS missing' 'warn' }
    elseif ($bios -eq 'check') { Add-Chip 'BIOS: check' 'warn' }
    elseif ($bios -like 'ok*') { Add-Chip 'BIOS ok' 'good' }
    Update-ActionButtons
}

# ---- the "which games" controls <-> the console's saved choices
function Set-UiSettings {
    param($S)
    $ui.Loading = $true
    $match = $false
    foreach ($n in 'Reg1', 'Reg2', 'Reg3', 'Reg4') {
        $on = ($ctl[$n].Tag -eq $S.Region)
        $ctl[$n].IsChecked = $on
        if ($on) { $match = $true }
    }
    $ui.CustomRegion = $(if ($match) { $null } else { $S.Region })
    $ctl.ChkUnl.IsChecked = [bool]$S.KeepUnlicensed
    $ctl.ChkAft.IsChecked = [bool]$S.KeepAftermarket
    $ctl.TxtTop.Text = [string][int]$S.Top
    $ctl.ModeCopy.IsChecked = ($S.Mode -eq 'copy')
    $ctl.ModeMove.IsChecked = ($S.Mode -eq 'move')
    $ctl.ModeLink.IsChecked = ($S.Mode -eq 'link')
    $ctl.ChkExtract.IsChecked = [bool]$S.Extract
    $ctl.ChkReport.IsChecked = [bool]$S.Report
    $ctl.ChkExtract.IsEnabled = ($S.Mode -ne 'link')
    $ui.Loading = $false
}

function Get-UiSettings {
    $region = $ui.CustomRegion
    foreach ($n in 'Reg1', 'Reg2', 'Reg3', 'Reg4') { if ($ctl[$n].IsChecked) { $region = $ctl[$n].Tag } }
    if (-not $region) { $region = 'USA,WORLD' }
    $mode = 'copy'
    foreach ($n in 'ModeCopy', 'ModeMove', 'ModeLink') { if ($ctl[$n].IsChecked) { $mode = $ctl[$n].Tag } }
    $top = 0
    if (-not [int]::TryParse($ctl.TxtTop.Text.Trim(), [ref]$top) -or $top -lt 0) { $top = 0 }
    return [pscustomobject]([ordered]@{
        Region = $region; KeepUnlicensed = [bool]$ctl.ChkUnl.IsChecked; KeepAftermarket = [bool]$ctl.ChkAft.IsChecked
        Top = $top; Report = [bool]$ctl.ChkReport.IsChecked; Mode = $mode; Extract = [bool]$ctl.ChkExtract.IsChecked
    })
}

function Save-UiSettings {
    if ($ui.Loading -or -not $ui.Current) { return }
    $s = Get-UiSettings
    Save-ConsoleSettings $ui.Current $s
    $ctl.ChkExtract.IsEnabled = ($s.Mode -ne 'link')
}

function Select-UiConsole {
    param([string]$Name)
    $ui.Current = $Name
    if ($Name) { Set-UiSettings (Get-ConsoleSettings $Name) }
    Update-ConsoleView
}

# =====================================================================
# Wiring
# =====================================================================
$ctl.ConsoleList.Add_SelectionChanged({
    if ($ui.Loading) { return }
    $sel = $ctl.ConsoleList.SelectedItem
    if ($sel) { Select-UiConsole ([string]$sel.Tag) }
})

foreach ($n in 'ActTorrent', 'ActPreview', 'ActClean', 'ActCompress', 'ActSend', 'ActCheck', 'ActClear') {
    $ctl[$n].Add_Click({ Start-GuiAction ([string]$this.Tag) })
}
$ctl.BtnDat.Add_Click({ Start-GuiAction 'getdat' })
$ctl.BtnDoctor.Add_Click({ Start-GuiAction 'doctor' })
$ctl.BtnSetup.Add_Click({ Start-GuiAction 'setup' })
$ctl.BtnInstall.Add_Click({ Start-GuiAction 'install' })
$ctl.BtnIgir.Add_Click({ Start-GuiAction 'updateigir' })
$ctl.BtnStop.Add_Click({ Stop-GuiAction })
$ctl.BtnClearLog.Add_Click({ $ctl.Log.Document.Blocks.Clear(); $script:logOpen = $false })
$ctl.BtnOpen.Add_Click({
    if ($ui.Current) {
        $dir = Join-Path $Root $ui.Current
        if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null }
        Start-Process explorer.exe $dir
    }
})

foreach ($n in 'Reg1', 'Reg2', 'Reg3', 'Reg4', 'ModeCopy', 'ModeMove', 'ModeLink', 'ChkUnl', 'ChkAft', 'ChkExtract', 'ChkReport') {
    $ctl[$n].Add_Click({ Save-UiSettings })
}
$ctl.TxtTop.Add_LostFocus({ Save-UiSettings })
$ctl.TxtTop.Add_PreviewTextInput({ if ($_.Text -notmatch '^\d+$') { $_.Handled = $true } })

# "+ Add a console": the consoles we know a DAT source for, that are not in the list yet.
$ctl.AddConsole.Add_Click({
    $have = @($ui.Rows | ForEach-Object { $_.Name })
    $known = @(@($DatSources.Keys) + @($RedumpSources.Keys) | Sort-Object -Unique | Where-Object { $_ -notin $have })
    if ($known.Count -eq 0) { Add-Log 'Every console we know a DAT source for is already in the list.' 'Yellow'; return }
    $dlg = [System.Windows.Markup.XamlReader]::Parse($dialogXaml)
    Set-DarkTitleBar $dlg
    $dlg.Owner = $window; $dlg.Height = 480; $dlg.SizeToContent = 'Manual'
    $dlg.FindName('Msg').Text = 'Which console do you want the game list (DAT) for? It joins the list once the DAT is downloaded.'
    $lb = New-Object System.Windows.Controls.ListBox
    $lb.Height = 270; $lb.Margin = New-Object System.Windows.Thickness 0, 14, 0, 0
    foreach ($k in $known) { $i = New-Object System.Windows.Controls.ListBoxItem; $i.Content = $k; [void]$lb.Items.Add($i) }
    $stack = $dlg.FindName('Msg').Parent
    $stack.Children.Insert(1, $lb)
    $btnPanel = $dlg.FindName('Buttons')
    $ui.AddPick = $null
    $cancel = New-Object System.Windows.Controls.Button; $cancel.Content = 'Cancel'; $cancel.MinWidth = 84
    $cancel.Add_Click({ $dlg.Close() }.GetNewClosure())
    $ok = New-Object System.Windows.Controls.Button; $ok.Content = 'Get DAT'; $ok.MinWidth = 84; $ok.Style = $dlg.FindResource('Primary'); $ok.Margin = New-Object System.Windows.Thickness 8, 0, 0, 0
    $ok.Add_Click({ if ($lb.SelectedItem) { $ui.AddPick = [string]$lb.SelectedItem.Content; $dlg.Close() } }.GetNewClosure())
    [void]$btnPanel.Children.Add($cancel); [void]$btnPanel.Children.Add($ok)
    [void]$dlg.ShowDialog()
    if ($ui.AddPick) { Start-GuiAction 'getdat' $ui.AddPick }
})

# Drains what the worker produced; shows its questions.
$timer = New-Object System.Windows.Threading.DispatcherTimer
$timer.Interval = [TimeSpan]::FromMilliseconds(50)
$timer.Add_Tick({
    if ($ui.InDialog) { return }
    Complete-Refresh
    $item = $null
    $n = 0
    $touched = $false
    while ($n -lt 300 -and $sync.Q.TryDequeue([ref]$item)) {
        $n++
        switch ($item.Kind) {
            'log' { Add-Log $item.Text $item.Color $item.NoNewline; $touched = $true }
            'ask' {
                if ($touched) { $ctl.Log.ScrollToEnd(); $touched = $false }
                $item.Answer = Get-Answer $item.Prompt
                [void]$item.Done.Set()
                return
            }
            'done' {
                try { $ui.Ps.EndInvoke($ui.Worker) } catch { }
                try { $ui.Ps.Runspace.Close(); $ui.Ps.Dispose() } catch { }
                $ui.Ps = $null; $ui.Worker = $null
                $stopped = $sync.Cancel
                Set-UiBusy $false $(if ($stopped) { 'Stopped' } else { 'Done' })
                Request-Refresh
                if ($ui.Current -and -not $ui.Busy) { Set-UiSettings (Get-ConsoleSettings $ui.Current) }
                $touched = $true
                if ($ui.AutoQueue -and $ui.AutoQueue.Count -gt 0) { Start-GuiAction ([string]$ui.AutoQueue.Dequeue()) }
            }
        }
    }
    if ($touched) { $ctl.Log.ScrollToEnd() }
})
$timer.Start()

$window.Add_Closing({
    if ($ui.Busy) {
        $r = [System.Windows.MessageBox]::Show('Something is still running. Stop it and close?', 'ROM Cleaner', 'YesNo', 'Question')
        if ($r -ne 'Yes') { $_.Cancel = $true; return }
        Stop-GuiAction
    }
})

# ---- first look
$script:logOpen = $false
$ui.PendingSelect = $Select
$ctl.StatusText.Text = 'Reading your consoles ...'
Update-ActionButtons
Request-Refresh

$window.Add_ContentRendered({
    if ($script:started) { return }
    $script:started = $true
    # First run (or the roms folder moved): run Setup right away.
    $saved = Get-Settings
    $stale = $saved -and $saved.RomsDir -and -not (Test-Path -LiteralPath $saved.RomsDir)
    if ($Shot) {
        $ui.AutoPending = $AutoRun   # starts once the console list has loaded
        return
    }
    $needIgir = -not (Test-Path -LiteralPath (Join-Path $Root 'igir.exe')) -and -not (Get-Command igir -ErrorAction SilentlyContinue)
    if ($needIgir -and ($saved -and -not $stale)) {
        Add-Log 'igir (the tool that does the matching) is not in this folder yet.' 'Cyan'
        Start-GuiAction 'updateigir'
        return
    }
    if (-not $saved -or $stale) {
        if ($needIgir) { $ui.AutoQueue = [System.Collections.Queue]::new(@('updateigir')) }
        if ($stale) { Add-Log "The saved EmuDeck roms folder is not there any more ($($saved.RomsDir)). Running setup again." 'Yellow' }
        else { Add-Log "First run: let's connect this folder to EmuDeck." 'Cyan' }
        Start-GuiAction 'setup'
    }
    else { Add-Log "Pick a console on the left. Settings are saved per console." 'DarkGray' }
})

if ($Shot) {
    # Test mode: draw the window to a picture, then leave.
    $window.Width = 1180; $window.Height = 800
    $shotWaited = 0
    $shotTimer = New-Object System.Windows.Threading.DispatcherTimer
    $shotTimer.Interval = [TimeSpan]::FromMilliseconds(1500)
    $shotTimer.Add_Tick({
        $shotWaited += 1.5
        # a question is open: draw it too, then answer it with its default
        if ($ui.InDialog -and $window.OwnedWindows.Count -gt 0) {
            $d = $window.OwnedWindows[0]
            $bmp = New-Object System.Windows.Media.Imaging.RenderTargetBitmap ([int]$d.ActualWidth), ([int]$d.ActualHeight), 96, 96, ([System.Windows.Media.PixelFormats]::Pbgra32)
            $bmp.Render($d)
            $enc = New-Object System.Windows.Media.Imaging.PngBitmapEncoder
            $enc.Frames.Add([System.Windows.Media.Imaging.BitmapFrame]::Create($bmp))
            $fs = [System.IO.File]::Create($Shot + '.dialog' + ($ui.DlgN = 1 + [int]$ui.DlgN) + '.png'); $enc.Save($fs); $fs.Close()
            $d.Close()
            return
        }
        if (($ui.Busy -or $ui.RowsPs -or $ui.AutoPending -or $ui.RefreshAgain) -and $shotWaited -lt 180) { return }
        $shotTimer.Stop()
        $tr = New-Object System.Windows.Documents.TextRange $window.FindName('Log').Document.ContentStart, $window.FindName('Log').Document.ContentEnd
        [System.IO.File]::WriteAllText($Shot + '.log.txt', $tr.Text)
        $w = [int]$window.ActualWidth; $h = [int]$window.ActualHeight
        $bmp = New-Object System.Windows.Media.Imaging.RenderTargetBitmap $w, $h, 96, 96, ([System.Windows.Media.PixelFormats]::Pbgra32)
        $bmp.Render($window)
        $enc = New-Object System.Windows.Media.Imaging.PngBitmapEncoder
        $enc.Frames.Add([System.Windows.Media.Imaging.BitmapFrame]::Create($bmp))
        $fs = [System.IO.File]::Create($Shot); $enc.Save($fs); $fs.Close()
        $window.Close()
    })
    $window.Add_ContentRendered({ $shotTimer.Start() })
}

[void]$window.ShowDialog()
$timer.Stop()
