# ============================================================================
#  PCScore - Punteggio Hardware del PC   (punteggi ufficiali WinSAT)
#  (c) 2026 Tenoreinformatico - Tutti i diritti riservati sull'opera.
#  Distribuito con licenza MIT (vedi file LICENSE): l'uso e la copia sono
#  consentiti solo mantenendo l'attribuzione a Tenoreinformatico.
#  Sviluppato con AI locale, sotto supervisione e controllo di Tenoreinformatico.
#  L'app legge i punteggi del sistema generati da WinSAT, lo strumento di
#  valutazione integrato in Windows: nessun benchmark interno, nessun download,
#  nessuna installazione. Portable al 100%. Lingua: italiano / inglese.
# ============================================================================

Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase, System.Windows.Forms

$ErrorActionPreference = 'Stop'

# ------------------------------------------------- Registrazione errori -----
function Log-Dbg($m) { try { Add-Content -Path "$env:TEMP\pcscore_debug.log" -Value ("{0:HH:mm:ss} {1}" -f (Get-Date), $m) -ErrorAction SilentlyContinue } catch { } }
Log-Dbg 'script avviato'

# ---------------------------------------------------------------- Lingua ----
$script:AppDir = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
$script:Lang = 'it'
try {
    $langFile = Join-Path $script:AppDir 'pcscore_lang.txt'
    if (Test-Path $langFile) {
        $saved = (Get-Content $langFile -Raw -ErrorAction SilentlyContinue)
        if ($saved -match 'en') { $script:Lang = 'en' } else { $script:Lang = 'it' }
    }
} catch { }

$script:Strings = @{
    it = @{
        app_title   = 'Punteggio Hardware del PC'
        by          = 'di Tenoreinformatico'
        subtitle    = 'Punteggi ufficiali di Windows: WinSAT, lo strumento di valutazione integrato nel sistema'
        lang        = 'Lingua'
        tab_score   = 'Punteggio'
        tab_results = 'Risultati'
        gauge_label = 'punteggio del sistema'
        lab_cpu     = 'Processore'
        lab_ram     = 'Memoria'
        lab_disk    = 'Disco'
        lab_3d      = 'Grafica 3D'
        lab_dwm     = 'Grafica Desktop'
        res_score_label = 'Punteggio del sistema:  '
        res_hint    = 'Premi "Esegui test WinSAT" per leggere i punteggi del sistema.'
        met         = 'punteggio WinSAT'
        res_score   = 'Il punteggio del sistema ({0}) è il più basso tra le componenti: {1}. {2} {3}'
        read_from   = 'Letti da'
        weakest_generic = 'componente con punteggio minimo'
        sep_and     = 'e'
        gpu_title   = 'Scheda video reale (rilevata dall''hardware del PC)'
        gpu_model   = 'Modello'
        gpu_type    = 'Tipo'
        gpu_vram    = 'Memoria video'
        gpu_driver  = 'Driver'
        gpu_integ   = 'Integrata nella CPU (condivide la RAM di sistema)'
        gpu_ded     = 'Dedicata (memoria video propria)'
        gpu_shared  = 'Condivide la RAM di sistema'
        gpu_none    = 'Scheda video non rilevata'
        gpu_fail    = 'Impossibile leggere la scheda video da questo PC.'
        other_cards = 'altre schede'
        other_integ = '(integrata)'
        note        = 'Da dove nascono i dati: Processore, Memoria e Disco vengono dai punteggi WinSAT (Windows System Assessment Tool). La scheda video invece è letta direttamente dall''hardware (Win32_VideoController e registro di sistema): il punteggio WinSAT della grafica si basa su un test DirectX di base ed è spesso ottimistico, soprattutto sulle schede integrate, quindi è usato solo come riferimento e non per il verdetto sul gaming.'
        btn_test    = 'Esegui test WinSAT'
        btn_admin   = 'Esegui come amministratore'
        st_running  = 'Eseguo Get-CimInstance Win32_WinSAT...'
        st_no_score = 'Nessuna valutazione WinSAT su questo PC ({0}). Per generarne una, apri Terminale (Amministratore) ed esegui: winsat formal (5-15 minuti), poi premi di nuovo il pulsante.'
        st_done     = 'Test eseguito: punteggi letti da {0} alle {1}'
        st_err      = 'Errore durante Get-CimInstance Win32_WinSAT: {0}'
        st_admin_run  = 'Eseguo il comando come amministratore: conferma la finestra di Windows (UAC)...'
        st_admin_done = 'Test come amministratore eseguito: punteggi letti da {0} alle {1}'
        st_admin_no   = 'Nessuna valutazione WinSAT su questo PC ({0}).'
        st_admin_fail = 'Lettura non riuscita: conferma UAC annullata o comando bloccato.'
        st_admin_err  = 'Esecuzione come amministratore non riuscita: conferma UAC annullata?'
        cpu_hi    = 'Solido: gaming e produttività senza problemi; per l''AI locale conta soprattutto la GPU.'
        cpu_mid   = 'Nella norma: gioco e uso quotidiano senza problemi; per l''AI locale serve una GPU valida.'
        cpu_ok    = 'Sufficiente: office, web e gaming leggero; nei carichi pesanti mostra i limiti.'
        cpu_low   = 'Limitato: adatto a uso base. Per giocare o usare AI locale conviene un processore più recente.'
        ram_hi    = 'Veloce per l''uso quotidiano; per l''AI locale conta anche la quantità di GB installati.'
        ram_mid   = 'Buona per gioco e produttività; per modelli AI in locale controlla di avere almeno 16-32 GB.'
        ram_ok    = 'Nella norma: va bene per uso quotidiano; con molte app aperte possono comparire rallentamenti.'
        ram_low   = 'Limitata: valuta di aggiungere RAM, ed è il miglioramento più economico che puoi fare.'
        disk_vfast = 'SSD NVMe molto veloce: Windows, giochi e programmi si aprono in pochi secondi.'
        disk_ssd   = 'SSD: sistema reattivo e tempi di caricamento brevi. Ottimo per giocare.'
        disk_ok    = 'Disco non velocissimo: funziona, ma un SSD lo renderebbe molto più reattivo.'
        disk_slow  = 'Disco lento o meccanico: è il collo di bottiglia numero uno. Un SSD è l''aggiornamento che cambia più la vita.'
        d3d       = 'Test DirectX di base di WinSAT: NON è un benchmark di gioco e può risultare alto anche su schede integrate. Il verdetto onesto sul gaming è nella sezione "Scheda video reale" qui sotto.'
        dwm_hi    = 'Fluida: interfaccia e video senza scatti, anche su più monitor.'
        dwm_ok    = 'Interfaccia nella norma: per l''uso quotidiano non è un problema.'
        cpu_age   = 'Nota onesta: le componenti sono di circa {0} anni. I punteggi restano buoni per l''uso quotidiano e per il gioco, ma per i carichi più pesanti (modelli AI grandi, gaming in 4K) il margine è più ridotto di quanto sembri.'
        gpu_unavail = 'Impossibile leggere la scheda video da questo PC.'
        gpu_verd_integ = 'Grafica INTEGRATA nella CPU: va bene per ufficio, video e giochi leggeri o e-sports, ma NON è adatta al gaming moderno AAA a dettagli alti. Il punteggio 9,9 di WinSAT non va preso come benchmark di gioco: misura un test DirectX di base, non i giochi reali.'
        gpu_hi    = 'Scheda DEDICATA potentissima (memoria video {0} GB): gaming moderno a dettagli alti in 1440p/4K senza problemi; per l''AI locale una buona quantità di memoria aiuta con modelli grandi.'
        gpu_mid   = 'Scheda DEDICATA valida (memoria video {0} GB): gaming moderno a dettagli alti in 1080p/1440p; per l''AI locale ok con modelli medio-grandi.'
        gpu_base  = 'Scheda DEDICATA di fascia base: gaming moderno a dettagli medi; per titoli AAA pesanti potrà servire abbassare qualche imposta.'
        gpu_low   = 'Scheda dedicata ma con poca memoria video: adatta a uso quotidiano e giochi leggeri; per il gaming moderno conviene una scheda più capiente.'
        gpu_unknown = 'Scheda DEDICATA: per un verdetto preciso sul gaming considera anche la quantità di memoria video, non leggibile su questo PC.'
    }
    en = @{
        app_title   = 'PC Hardware Score'
        by          = 'by Tenoreinformatico'
        subtitle    = 'Official Windows scores: WinSAT, the assessment tool built into the system'
        lang        = 'Language'
        tab_score   = 'Score'
        tab_results = 'Results'
        gauge_label = 'system score'
        lab_cpu     = 'Processor'
        lab_ram     = 'Memory'
        lab_disk    = 'Disk'
        lab_3d      = '3D Graphics'
        lab_dwm     = 'Desktop Graphics'
        res_score_label = 'System score:  '
        res_hint    = 'Press "Run WinSAT test" to read the system scores.'
        met         = 'WinSAT score'
        res_score   = 'The system score ({0}) is the lowest among the components: {1}. {2} {3}'
        read_from   = 'Read from'
        weakest_generic = 'component with the lowest score'
        sep_and     = 'and'
        gpu_title   = 'Real graphics card (detected from the PC hardware)'
        gpu_model   = 'Model'
        gpu_type    = 'Type'
        gpu_vram    = 'Video memory'
        gpu_driver  = 'Driver'
        gpu_integ   = 'Integrated in the CPU (shares the system RAM)'
        gpu_ded     = 'Dedicated (has its own video memory)'
        gpu_shared  = 'Shares the system RAM'
        gpu_none    = 'Graphics card not detected'
        gpu_fail    = 'Unable to read the graphics card on this PC.'
        other_cards = 'other cards'
        other_integ = '(integrated)'
        note        = 'Where the data comes from: Processor, Memory and Disk use the WinSAT scores (Windows System Assessment Tool). The graphics card is instead read directly from the hardware (Win32_VideoController and the system registry): the WinSAT graphics score is based on a basic DirectX test and is often optimistic, especially on integrated cards, so it is used only as a reference and not for the gaming verdict.'
        btn_test    = 'Run WinSAT test'
        btn_admin   = 'Run as administrator'
        st_running  = 'Running Get-CimInstance Win32_WinSAT...'
        st_no_score = 'No WinSAT assessment on this PC ({0}). To create one, open Terminal (Administrator) and run: winsat formal (5-15 minutes), then press the button again.'
        st_done     = 'Test done: scores read from {0} at {1}'
        st_err      = 'Error while running Get-CimInstance Win32_WinSAT: {0}'
        st_admin_run  = 'Running the command as administrator: confirm the Windows prompt (UAC)...'
        st_admin_done = 'Administrator test done: scores read from {0} at {1}'
        st_admin_no   = 'No WinSAT assessment on this PC ({0}).'
        st_admin_fail = 'Read failed: UAC confirmation cancelled or command blocked.'
        st_admin_err  = 'Administrator run failed: was the UAC confirmation cancelled?'
        cpu_hi    = 'Solid: gaming and productivity without issues; for local AI the GPU matters most.'
        cpu_mid   = 'Normal: gaming and daily use without issues; local AI needs a valid GPU.'
        cpu_ok    = 'Adequate: office, web and light gaming; it shows its limits under heavy loads.'
        cpu_low   = 'Limited: fine for basic use. For gaming or local AI, a newer processor is recommended.'
        ram_hi    = 'Fast for daily use; for local AI the amount of installed GB also matters.'
        ram_mid   = 'Good for gaming and productivity; for local AI models make sure you have at least 16-32 GB.'
        ram_ok    = 'Normal: fine for daily use; many open apps may cause slowdowns.'
        ram_low   = 'Limited: consider adding RAM, it is the cheapest upgrade you can make.'
        disk_vfast = 'Very fast NVMe SSD: Windows, games and programs open in seconds.'
        disk_ssd   = 'SSD: responsive system and short load times. Great for gaming.'
        disk_ok    = 'Not the fastest disk: it works, but an SSD would make it much more responsive.'
        disk_slow  = 'Slow or mechanical disk: it is the number one bottleneck. An SSD is the upgrade that changes the most.'
        d3d       = 'WinSAT basic DirectX test: NOT a gaming benchmark, and it can score high even on integrated cards. The honest gaming verdict is in the "Real graphics card" section below.'
        dwm_hi    = 'Smooth: interface and video without stutter, also on multiple monitors.'
        dwm_ok    = 'Normal interface: not a problem for daily use.'
        cpu_age   = 'Honest note: the components are about {0} years old. The scores stay good for daily use and gaming, but for heavier workloads (large AI models, 4K gaming) the margin is smaller than it looks.'
        gpu_unavail = 'Unable to read the graphics card on this PC.'
        gpu_verd_integ = 'INTEGRATED graphics in the CPU: fine for office work, video and light or e-sports games, but NOT suitable for modern AAA gaming at high settings. WinSAT''s 9.9 score should not be taken as a gaming benchmark: it measures a basic DirectX test, not real games.'
        gpu_hi    = 'Very strong DEDICATED card ({0} GB video memory): modern gaming at high settings in 1440p/4K without problems; for local AI, plenty of memory helps with large models.'
        gpu_mid   = 'Valid DEDICATED card ({0} GB video memory): modern gaming at high settings in 1080p/1440p; for local AI, OK with medium-large models.'
        gpu_base  = 'Entry-level DEDICATED card: modern gaming at medium settings; for heavy AAA titles you may need to lower some settings.'
        gpu_low   = 'Dedicated card but with little video memory: fine for daily use and light games; for modern gaming a card with more memory is recommended.'
        gpu_unknown = 'DEDICATED card: for a precise gaming verdict also consider the amount of video memory, which is not readable on this PC.'
    }
}
$script:SuppressLangEvent = $false

function T($key) {
    $v = $script:Strings[$script:Lang][$key]
    if ($null -eq $v) { $v = $script:Strings['it'][$key] }
    if ($null -eq $v) { return $key }
    return $v
}

# ---------------------------------------------------------------- XAML -----
$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Punteggio Hardware del PC" Height="700" Width="1000"
        MinWidth="760" MinHeight="560"
        WindowStartupLocation="CenterScreen" ResizeMode="CanResize" FontFamily="Segoe UI">
  <Window.Background>
    <LinearGradientBrush StartPoint="0,0" EndPoint="1,1">
      <GradientStop Color="#15162A" Offset="0"/>
      <GradientStop Color="#1B1C2E" Offset="0.5"/>
      <GradientStop Color="#14151F" Offset="1"/>
    </LinearGradientBrush>
  </Window.Background>

  <Window.Resources>
    <Style TargetType="ToolTip">
      <Setter Property="Background" Value="#26283E"/>
      <Setter Property="Foreground" Value="#E8E9F2"/>
      <Setter Property="BorderBrush" Value="#4A4C6E"/>
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="Padding" Value="10,8"/>
      <Setter Property="FontSize" Value="12"/>
      <Setter Property="MaxWidth" Value="320"/>
    </Style>
    <!-- Scrollbar sottile e scuro per la sezione Risultati -->
    <Style TargetType="ScrollBar">
      <Setter Property="Width" Value="10"/>
      <Setter Property="Background" Value="Transparent"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="ScrollBar">
            <Grid Background="Transparent">
              <Track x:Name="PART_Track" IsDirectionReversed="True">
                <Track.Thumb>
                  <Thumb>
                    <Thumb.Template>
                      <ControlTemplate TargetType="Thumb">
                        <Border Background="#4A4C6E" CornerRadius="5" Margin="2,2"/>
                      </ControlTemplate>
                    </Thumb.Template>
                  </Thumb>
                </Track.Thumb>
                <Track.IncreaseRepeatButton>
                  <RepeatButton Command="ScrollBar.PageDownCommand" Opacity="0" Focusable="False"/>
                </Track.IncreaseRepeatButton>
                <Track.DecreaseRepeatButton>
                  <RepeatButton Command="ScrollBar.PageUpCommand" Opacity="0" Focusable="False"/>
                </Track.DecreaseRepeatButton>
              </Track>
            </Grid>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
      <Style.Triggers>
        <Trigger Property="Orientation" Value="Horizontal">
          <Setter Property="Width" Value="Auto"/>
          <Setter Property="Height" Value="10"/>
        </Trigger>
      </Style.Triggers>
    </Style>
    <Style x:Key="TabBtn" TargetType="RadioButton">
      <Setter Property="Foreground" Value="#9A9BB8"/>
      <Setter Property="FontSize" Value="14"/>
      <Setter Property="FontWeight" Value="SemiBold"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="RadioButton">
            <Border x:Name="Bd" Background="#242540" CornerRadius="18" Padding="22,8" Margin="0,0,8,0">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsChecked" Value="True">
                <Setter TargetName="Bd" Property="Background" Value="#5CC8FF"/>
                <Setter Property="Foreground" Value="#0B1220"/>
              </Trigger>
              <MultiTrigger>
                <MultiTrigger.Conditions>
                  <Condition Property="IsMouseOver" Value="True"/>
                  <Condition Property="IsChecked" Value="False"/>
                </MultiTrigger.Conditions>
                <Setter TargetName="Bd" Property="Background" Value="#30324E"/>
              </MultiTrigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <!-- Menu a tendina lingua, in tema scuro -->
    <Style x:Key="LangItem" TargetType="ComboBoxItem">
      <Setter Property="Foreground" Value="#C9CAE0"/>
      <Setter Property="FontSize" Value="12.5"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="ComboBoxItem">
            <Border x:Name="Bd" Background="Transparent" CornerRadius="6" Padding="12,7" Margin="3,1">
              <ContentPresenter/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsHighlighted" Value="True"><Setter TargetName="Bd" Property="Background" Value="#34365A"/></Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style x:Key="LangCombo" TargetType="ComboBox">
      <Setter Property="Background" Value="#242540"/>
      <Setter Property="Foreground" Value="#E8E9F2"/>
      <Setter Property="BorderBrush" Value="#4A4C6E"/>
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="FontSize" Value="12.5"/>
      <Setter Property="ItemContainerStyle" Value="{StaticResource LangItem}"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="ComboBox">
            <Grid>
              <ToggleButton x:Name="ToggleButton" Focusable="False" ClickMode="Press"
                            IsChecked="{Binding IsDropDownOpen, Mode=TwoWay, RelativeSource={RelativeSource TemplatedParent}}">
                <ToggleButton.Template>
                  <ControlTemplate TargetType="ToggleButton">
                    <Border Background="#242540" BorderBrush="#4A4C6E" BorderThickness="1" CornerRadius="9" Padding="12,7">
                      <Grid>
                        <ContentPresenter Content="{Binding SelectionBoxItem, RelativeSource={RelativeSource AncestorType=ComboBox}}" TextElement.Foreground="#E8E9F2" VerticalAlignment="Center" Margin="0,0,18,0"/>
                        <Path Fill="#9A9BB8" HorizontalAlignment="Right" VerticalAlignment="Center" Data="M 0 0 L 8 0 L 4 5 Z" Margin="0,1,2,0"/>
                      </Grid>
                    </Border>
                  </ControlTemplate>
                </ToggleButton.Template>
              </ToggleButton>
              <Popup Placement="Bottom" IsOpen="{TemplateBinding IsDropDownOpen}" AllowsTransparency="True" Focusable="False" PopupAnimation="Fade">
                <Border Background="#26283E" BorderBrush="#4A4C6E" BorderThickness="1" CornerRadius="9" MinWidth="{Binding ActualWidth, RelativeSource={RelativeSource TemplatedParent}}">
                  <StackPanel IsItemsHost="True" Margin="2,4"/>
                </Border>
              </Popup>
            </Grid>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
  </Window.Resources>

  <Grid Margin="30,24,30,20">
    <Grid.RowDefinitions>
      <RowDefinition Height="Auto"/>
      <RowDefinition Height="Auto"/>
      <RowDefinition Height="*"/>
      <RowDefinition Height="Auto"/>
    </Grid.RowDefinitions>

    <!-- Header (WrapPanel: su finestre strette il menu lingua va a capo invece di uscire dallo schermo) -->
    <WrapPanel Grid.Row="0" Margin="0,0,0,18" Orientation="Horizontal">
      <StackPanel Margin="0,0,16,0">
        <StackPanel Orientation="Horizontal">
          <TextBlock x:Name="TxtTitle" Text="Punteggio Hardware del PC" FontSize="27" FontWeight="Bold" Foreground="#FFFFFF"/>
          <Border Background="#2A2C4A" CornerRadius="10" Padding="10,3" Margin="14,6,0,0" VerticalAlignment="Center">
            <TextBlock x:Name="TxtBadge" Text="di Tenoreinformatico" FontSize="11.5" Foreground="#8FD4FF"/>
          </Border>
        </StackPanel>
        <TextBlock x:Name="TxtSubtitle" Text="Punteggi ufficiali di Windows: WinSAT, lo strumento di valutazione integrato nel sistema"
                   FontSize="13" Foreground="#8B8CA8" Margin="0,5,0,0" TextWrapping="Wrap"/>
      </StackPanel>
      <StackPanel Orientation="Horizontal" VerticalAlignment="Center" Margin="0,6,0,0">
        <TextBlock x:Name="LabLang" Text="Lingua" Foreground="#8B8CA8" FontSize="12.5" VerticalAlignment="Center" Margin="0,0,8,0"/>
        <ComboBox x:Name="CmbLang" Style="{StaticResource LangCombo}" Width="118" SelectedIndex="0">
          <ComboBoxItem Content="Italiano"/>
          <ComboBoxItem Content="English"/>
        </ComboBox>
      </StackPanel>
    </WrapPanel>

    <!-- Navigazione -->
    <StackPanel Grid.Row="1" Orientation="Horizontal" Margin="0,0,0,16">
      <RadioButton x:Name="TabScore"   Style="{StaticResource TabBtn}" Content="Punteggio"  IsChecked="True"/>
      <RadioButton x:Name="TabResults" Style="{StaticResource TabBtn}" Content="Risultati"/>
    </StackPanel>

    <!-- Pannello PUNTEGGIO -->
    <Grid x:Name="PnlScore" Grid.Row="2">
      <Grid.ColumnDefinitions>
        <ColumnDefinition Width="240"/>
        <ColumnDefinition Width="*"/>
      </Grid.ColumnDefinitions>

      <Grid Grid.Column="0" VerticalAlignment="Center">
        <Ellipse Width="196" Height="196" Stroke="#2C2E48" StrokeThickness="15" HorizontalAlignment="Center" VerticalAlignment="Center"/>
        <Ellipse x:Name="GaugeRing" Width="196" Height="196" Stroke="#5CC8FF" StrokeThickness="15"
                 HorizontalAlignment="Center" VerticalAlignment="Center" RenderTransformOrigin="0.5,0.5">
          <Ellipse.RenderTransform><RotateTransform Angle="-90"/></Ellipse.RenderTransform>
        </Ellipse>
        <StackPanel x:Name="GaugeCenter" HorizontalAlignment="Center" VerticalAlignment="Center">
          <TextBlock x:Name="TxtScore" Text="--" FontSize="54" FontWeight="Bold" Foreground="#FFFFFF" HorizontalAlignment="Center"/>
          <TextBlock x:Name="TxtGaugeLabel" Text="punteggio del sistema" FontSize="11.5" Foreground="#8B8CA8" HorizontalAlignment="Center"/>
        </StackPanel>
      </Grid>

      <!-- Barre componenti -->
      <StackPanel Grid.Column="1" VerticalAlignment="Center">
        <Grid x:Name="RowCpu" Margin="0,0,0,15">
          <Grid.ColumnDefinitions><ColumnDefinition Width="150"/><ColumnDefinition Width="*"/><ColumnDefinition Width="54"/></Grid.ColumnDefinitions>
          <TextBlock x:Name="LabCpu" Text="Processore" Foreground="#C9CAE0" FontSize="14" VerticalAlignment="Center"/>
          <Border Grid.Column="1" Background="#2C2E48" CornerRadius="5" Height="11" VerticalAlignment="Center">
            <Border x:Name="BarCpu" Background="#5CC8FF" CornerRadius="5" Height="11" HorizontalAlignment="Left" Width="0"/>
          </Border>
          <TextBlock x:Name="ValCpu" Grid.Column="2" Foreground="#EDEDF6" FontSize="14" FontWeight="SemiBold" HorizontalAlignment="Right" VerticalAlignment="Center" Text="--"/>
        </Grid>
        <Grid x:Name="RowRam" Margin="0,0,0,15">
          <Grid.ColumnDefinitions><ColumnDefinition Width="150"/><ColumnDefinition Width="*"/><ColumnDefinition Width="54"/></Grid.ColumnDefinitions>
          <TextBlock x:Name="LabRam" Text="Memoria" Foreground="#C9CAE0" FontSize="14" VerticalAlignment="Center"/>
          <Border Grid.Column="1" Background="#2C2E48" CornerRadius="5" Height="11" VerticalAlignment="Center">
            <Border x:Name="BarRam" Background="#7DD3A0" CornerRadius="5" Height="11" HorizontalAlignment="Left" Width="0"/>
          </Border>
          <TextBlock x:Name="ValRam" Grid.Column="2" Foreground="#EDEDF6" FontSize="14" FontWeight="SemiBold" HorizontalAlignment="Right" VerticalAlignment="Center" Text="--"/>
        </Grid>
        <Grid x:Name="RowDisk" Margin="0,0,0,15">
          <Grid.ColumnDefinitions><ColumnDefinition Width="150"/><ColumnDefinition Width="*"/><ColumnDefinition Width="54"/></Grid.ColumnDefinitions>
          <TextBlock x:Name="LabDisk" Text="Disco" Foreground="#C9CAE0" FontSize="14" VerticalAlignment="Center"/>
          <Border Grid.Column="1" Background="#2C2E48" CornerRadius="5" Height="11" VerticalAlignment="Center">
            <Border x:Name="BarDisk" Background="#FFB86B" CornerRadius="5" Height="11" HorizontalAlignment="Left" Width="0"/>
          </Border>
          <TextBlock x:Name="ValDisk" Grid.Column="2" Foreground="#EDEDF6" FontSize="14" FontWeight="SemiBold" HorizontalAlignment="Right" VerticalAlignment="Center" Text="--"/>
        </Grid>
        <Grid x:Name="Row3d" Margin="0,0,0,15">
          <Grid.ColumnDefinitions><ColumnDefinition Width="150"/><ColumnDefinition Width="*"/><ColumnDefinition Width="54"/></Grid.ColumnDefinitions>
          <TextBlock x:Name="Lab3d" Text="Grafica 3D" Foreground="#C9CAE0" FontSize="14" VerticalAlignment="Center"/>
          <Border Grid.Column="1" Background="#2C2E48" CornerRadius="5" Height="11" VerticalAlignment="Center">
            <Border x:Name="Bar3d" Background="#C792EA" CornerRadius="5" Height="11" HorizontalAlignment="Left" Width="0"/>
          </Border>
          <TextBlock x:Name="Val3d" Grid.Column="2" Foreground="#EDEDF6" FontSize="14" FontWeight="SemiBold" HorizontalAlignment="Right" VerticalAlignment="Center" Text="--"/>
        </Grid>
        <Grid x:Name="RowDwm">
          <Grid.ColumnDefinitions><ColumnDefinition Width="150"/><ColumnDefinition Width="*"/><ColumnDefinition Width="54"/></Grid.ColumnDefinitions>
          <TextBlock x:Name="LabDwm" Text="Grafica Desktop" Foreground="#C9CAE0" FontSize="14" VerticalAlignment="Center"/>
          <Border Grid.Column="1" Background="#2C2E48" CornerRadius="5" Height="11" VerticalAlignment="Center">
            <Border x:Name="BarDwm" Background="#F07178" CornerRadius="5" Height="11" HorizontalAlignment="Left" Width="0"/>
          </Border>
          <TextBlock x:Name="ValDwm" Grid.Column="2" Foreground="#EDEDF6" FontSize="14" FontWeight="SemiBold" HorizontalAlignment="Right" VerticalAlignment="Center" Text="--"/>
        </Grid>
      </StackPanel>
    </Grid>

    <!-- Pannello RISULTATI -->
    <Border x:Name="PnlResults" Grid.Row="2" Background="#20213A" CornerRadius="14" Padding="26,20" Visibility="Collapsed">
      <ScrollViewer VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Disabled" PanningMode="VerticalOnly">
      <StackPanel>
        <StackPanel Orientation="Horizontal" Margin="0,0,0,4">
          <TextBlock x:Name="TxtResScoreLabel" Text="Punteggio del sistema:  " FontSize="16" Foreground="#C9CAE0" VerticalAlignment="Center"/>
          <TextBlock x:Name="TxtResScore" Text="--" FontSize="34" FontWeight="Bold" Foreground="#5CC8FF" VerticalAlignment="Center"/>
        </StackPanel>
        <TextBlock x:Name="TxtResExplain" TextWrapping="Wrap" FontSize="13" Foreground="#9A9BB8" Margin="0,2,0,16"
                   Text="Premi &quot;Esegui test WinSAT&quot; per leggere i punteggi del sistema."/>
        <Separator Background="#30324E" Margin="0,0,0,14"/>

        <StackPanel Margin="0,0,0,13">
          <Grid>
            <Grid.ColumnDefinitions><ColumnDefinition Width="170"/><ColumnDefinition Width="60"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
            <TextBlock x:Name="ResLabCpu" Text="Processore" Foreground="#C9CAE0" FontSize="13.5" FontWeight="SemiBold" VerticalAlignment="Center"/>
            <TextBlock x:Name="ResValCpu" Grid.Column="1" Text="--" Foreground="#EDEDF6" FontSize="13.5" FontWeight="Bold" VerticalAlignment="Center"/>
            <TextBlock x:Name="ResMetCpu" Grid.Column="2" Text="" Foreground="#6E7090" FontSize="11.5" VerticalAlignment="Center" Margin="10,0,0,0"/>
          </Grid>
          <TextBlock x:Name="ResDescCpu" TextWrapping="Wrap" FontSize="12.5" Foreground="#9A9BB8" Margin="0,3,0,0" Text="--"/>
        </StackPanel>

        <StackPanel Margin="0,0,0,13">
          <Grid>
            <Grid.ColumnDefinitions><ColumnDefinition Width="170"/><ColumnDefinition Width="60"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
            <TextBlock x:Name="ResLabRam" Text="Memoria" Foreground="#C9CAE0" FontSize="13.5" FontWeight="SemiBold" VerticalAlignment="Center"/>
            <TextBlock x:Name="ResValRam" Grid.Column="1" Text="--" Foreground="#EDEDF6" FontSize="13.5" FontWeight="Bold" VerticalAlignment="Center"/>
            <TextBlock x:Name="ResMetRam" Grid.Column="2" Text="" Foreground="#6E7090" FontSize="11.5" VerticalAlignment="Center" Margin="10,0,0,0"/>
          </Grid>
          <TextBlock x:Name="ResDescRam" TextWrapping="Wrap" FontSize="12.5" Foreground="#9A9BB8" Margin="0,3,0,0" Text="--"/>
        </StackPanel>

        <StackPanel Margin="0,0,0,13">
          <Grid>
            <Grid.ColumnDefinitions><ColumnDefinition Width="170"/><ColumnDefinition Width="60"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
            <TextBlock x:Name="ResLabDisk" Text="Disco" Foreground="#C9CAE0" FontSize="13.5" FontWeight="SemiBold" VerticalAlignment="Center"/>
            <TextBlock x:Name="ResValDisk" Grid.Column="1" Text="--" Foreground="#EDEDF6" FontSize="13.5" FontWeight="Bold" VerticalAlignment="Center"/>
            <TextBlock x:Name="ResMetDisk" Grid.Column="2" Text="" Foreground="#6E7090" FontSize="11.5" VerticalAlignment="Center" Margin="10,0,0,0"/>
          </Grid>
          <TextBlock x:Name="ResDescDisk" TextWrapping="Wrap" FontSize="12.5" Foreground="#9A9BB8" Margin="0,3,0,0" Text="--"/>
        </StackPanel>

        <StackPanel Margin="0,0,0,13">
          <Grid>
            <Grid.ColumnDefinitions><ColumnDefinition Width="170"/><ColumnDefinition Width="60"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
            <TextBlock x:Name="ResLab3d" Text="Grafica 3D" Foreground="#C9CAE0" FontSize="13.5" FontWeight="SemiBold" VerticalAlignment="Center"/>
            <TextBlock x:Name="ResVal3d" Grid.Column="1" Text="--" Foreground="#EDEDF6" FontSize="13.5" FontWeight="Bold" VerticalAlignment="Center"/>
            <TextBlock x:Name="ResMet3d" Grid.Column="2" Text="" Foreground="#6E7090" FontSize="11.5" VerticalAlignment="Center" Margin="10,0,0,0"/>
          </Grid>
          <TextBlock x:Name="ResDesc3d" TextWrapping="Wrap" FontSize="12.5" Foreground="#9A9BB8" Margin="0,3,0,0" Text="--"/>
        </StackPanel>

        <StackPanel>
          <Grid>
            <Grid.ColumnDefinitions><ColumnDefinition Width="170"/><ColumnDefinition Width="60"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
            <TextBlock x:Name="ResLabDwm" Text="Grafica Desktop" Foreground="#C9CAE0" FontSize="13.5" FontWeight="SemiBold" VerticalAlignment="Center"/>
            <TextBlock x:Name="ResValDwm" Grid.Column="1" Text="--" Foreground="#EDEDF6" FontSize="13.5" FontWeight="Bold" VerticalAlignment="Center"/>
            <TextBlock x:Name="ResMetDwm" Grid.Column="2" Text="" Foreground="#6E7090" FontSize="11.5" VerticalAlignment="Center" Margin="10,0,0,0"/>
          </Grid>
          <TextBlock x:Name="ResDescDwm" TextWrapping="Wrap" FontSize="12.5" Foreground="#9A9BB8" Margin="0,3,0,0" Text="--"/>
        </StackPanel>

        <Separator Background="#30324E" Margin="0,8,0,14"/>

        <!-- Scheda video reale: letta dall'hardware, non dai punteggi WinSAT -->
        <TextBlock x:Name="TxtGpuTitle" Text="Scheda video reale (rilevata dall'hardware del PC)" FontSize="15" FontWeight="Bold" Foreground="#FFFFFF" Margin="0,0,0,10"/>
        <StackPanel Margin="0,0,0,7">
          <Grid>
            <Grid.ColumnDefinitions><ColumnDefinition Width="170"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
            <TextBlock x:Name="LabGpuModel" Text="Modello" Foreground="#C9CAE0" FontSize="13.5" FontWeight="SemiBold" VerticalAlignment="Center"/>
            <TextBlock x:Name="ResGpuModel" Grid.Column="1" Text="--" Foreground="#EDEDF6" FontSize="13.5" FontWeight="Bold" VerticalAlignment="Center" TextWrapping="Wrap"/>
          </Grid>
        </StackPanel>
        <StackPanel Margin="0,0,0,7">
          <Grid>
            <Grid.ColumnDefinitions><ColumnDefinition Width="170"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
            <TextBlock x:Name="LabGpuType" Text="Tipo" Foreground="#C9CAE0" FontSize="13.5" FontWeight="SemiBold" VerticalAlignment="Center"/>
            <TextBlock x:Name="ResGpuType" Grid.Column="1" Text="--" Foreground="#EDEDF6" FontSize="13.5" VerticalAlignment="Center" TextWrapping="Wrap"/>
          </Grid>
        </StackPanel>
        <StackPanel Margin="0,0,0,7">
          <Grid>
            <Grid.ColumnDefinitions><ColumnDefinition Width="170"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
            <TextBlock x:Name="LabGpuVram" Text="Memoria video" Foreground="#C9CAE0" FontSize="13.5" FontWeight="SemiBold" VerticalAlignment="Center"/>
            <TextBlock x:Name="ResGpuVram" Grid.Column="1" Text="--" Foreground="#EDEDF6" FontSize="13.5" VerticalAlignment="Center" TextWrapping="Wrap"/>
          </Grid>
        </StackPanel>
        <StackPanel Margin="0,0,0,10">
          <Grid>
            <Grid.ColumnDefinitions><ColumnDefinition Width="170"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
            <TextBlock x:Name="LabGpuDriver" Text="Driver" Foreground="#C9CAE0" FontSize="13.5" FontWeight="SemiBold" VerticalAlignment="Center"/>
            <TextBlock x:Name="ResGpuDriver" Grid.Column="1" Text="--" Foreground="#EDEDF6" FontSize="13.5" VerticalAlignment="Center" TextWrapping="Wrap"/>
          </Grid>
        </StackPanel>
        <TextBlock x:Name="ResDescGpu" TextWrapping="Wrap" FontSize="12.5" Foreground="#9A9BB8" Text="--"/>

        <TextBlock x:Name="TxtResNote" TextWrapping="Wrap" FontSize="11.5" Foreground="#5D5F7E" Margin="0,16,0,0"
                   Text="Da dove nascono i dati: Processore, Memoria e Disco vengono dai punteggi WinSAT (Windows System Assessment Tool). La scheda video invece è letta direttamente dall'hardware (Win32_VideoController e registro di sistema): il punteggio WinSAT della grafica si basa su un test DirectX di base ed è spesso ottimistico, soprattutto sulle schede integrate, quindi è usato solo come riferimento e non per il verdetto sul gaming."/>
      </StackPanel>
      </ScrollViewer>
    </Border>

    <!-- Footer -->
    <Grid Grid.Row="3" Margin="0,16,0,0">
      <Grid.RowDefinitions>
        <RowDefinition Height="Auto"/>
        <RowDefinition Height="Auto"/>
      </Grid.RowDefinitions>
      <WrapPanel Grid.Row="0">
        <Button x:Name="BtnTest" Content="Esegui test WinSAT" Padding="20,10" FontSize="14" FontWeight="SemiBold"
                Foreground="#0B1220" Background="#5CC8FF" BorderThickness="0" Cursor="Hand" Margin="0,0,10,0">
          <Button.Template>
            <ControlTemplate TargetType="Button">
              <Border Background="{TemplateBinding Background}" CornerRadius="9" Padding="{TemplateBinding Padding}">
                <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
              </Border>
              <ControlTemplate.Triggers>
                <Trigger Property="IsMouseOver" Value="True"><Setter Property="Background" Value="#8AD6FF"/></Trigger>
                <Trigger Property="IsEnabled" Value="False"><Setter Property="Opacity" Value="0.5"/></Trigger>
              </ControlTemplate.Triggers>
            </ControlTemplate>
          </Button.Template>
        </Button>
        <Button x:Name="BtnTestAdmin" Content="Esegui come amministratore" Padding="16,10" FontSize="13"
                Foreground="#C9CAE0" Background="#2A2C4A" BorderThickness="1" BorderBrush="#4A4C6E" Cursor="Hand">
          <Button.Template>
            <ControlTemplate TargetType="Button">
              <Border Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="9" Padding="{TemplateBinding Padding}">
                <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
              </Border>
              <ControlTemplate.Triggers>
                <Trigger Property="IsMouseOver" Value="True"><Setter Property="Background" Value="#34365A"/></Trigger>
                <Trigger Property="IsEnabled" Value="False"><Setter Property="Opacity" Value="0.5"/></Trigger>
              </ControlTemplate.Triggers>
            </ControlTemplate>
          </Button.Template>
        </Button>
      </WrapPanel>
      <StackPanel Grid.Row="1" Margin="0,10,0,0">
        <TextBlock x:Name="TxtStatus" Foreground="#8B8CA8" FontSize="12.5" Text="" TextWrapping="Wrap"/>
      </StackPanel>
    </Grid>
  </Grid>
</Window>
'@

$reader = New-Object System.Xml.XmlNodeReader ([xml]$xaml)
$window = [Windows.Markup.XamlReader]::Load($reader)

# Icona dell'app (PCScore.ico, nella stessa cartella dello script)
try {
    $iconPath = Join-Path $script:AppDir 'PCScore.ico'
    if (Test-Path $iconPath) { $window.Icon = [System.Drawing.Icon]::new($iconPath) }
} catch { }

# Registrazione di eventuali errori fatali (anche se la finestra si chiude)
try {
    [AppDomain]::CurrentDomain.Add_UnhandledException({ Log-Dbg "FATALE AppDomain: $($_.ExceptionObject)" })
    $script:Disp = [System.Windows.Threading.Dispatcher]::CurrentDispatcher
    $script:Disp.Add_UnhandledException({ param($s, $e) Log-Dbg "FATALE Dispatcher: $($e.Exception.Message)"; $e.Handled = $true })
} catch { }

# ---------------------------------------------------------------- Helpers --
$script:RingRadius    = 90.5
$script:Circumference = 2 * [Math]::PI * $script:RingRadius

# Applica la lingua a tutti i testi statici dell'interfaccia
function Apply-Language($lang) {
    $script:Lang = $lang
    $w = $window
    $w.Title                       = T 'app_title'
    $w.FindName('TxtTitle').Text   = T 'app_title'
    $w.FindName('TxtBadge').Text   = T 'by'
    $w.FindName('TxtSubtitle').Text= T 'subtitle'
    $w.FindName('LabLang').Text    = T 'lang'
    $w.FindName('TabScore').Content   = T 'tab_score'
    $w.FindName('TabResults').Content = T 'tab_results'
    $w.FindName('TxtGaugeLabel').Text = T 'gauge_label'
    $w.FindName('LabCpu').Text = T 'lab_cpu';  $w.FindName('ResLabCpu').Text = T 'lab_cpu'
    $w.FindName('LabRam').Text = T 'lab_ram';  $w.FindName('ResLabRam').Text = T 'lab_ram'
    $w.FindName('LabDisk').Text = T 'lab_disk'; $w.FindName('ResLabDisk').Text = T 'lab_disk'
    $w.FindName('Lab3d').Text = T 'lab_3d';    $w.FindName('ResLab3d').Text = T 'lab_3d'
    $w.FindName('LabDwm').Text = T 'lab_dwm';  $w.FindName('ResLabDwm').Text = T 'lab_dwm'
    $w.FindName('TxtResScoreLabel').Text = T 'res_score_label'
    $w.FindName('TxtGpuTitle').Text = T 'gpu_title'
    $w.FindName('LabGpuModel').Text  = T 'gpu_model'
    $w.FindName('LabGpuType').Text   = T 'gpu_type'
    $w.FindName('LabGpuVram').Text   = T 'gpu_vram'
    $w.FindName('LabGpuDriver').Text = T 'gpu_driver'
    $w.FindName('BtnTest').Content    = T 'btn_test'
    $w.FindName('BtnTestAdmin').Content = T 'btn_admin'
    $w.FindName('TxtResNote').Text = T 'note'
    if (-not $script:LastResult) { $w.FindName('TxtResExplain').Text = T 'res_hint' }
    # Allinea il menu a tendina senza ri-scatenare l'evento
    $script:SuppressLangEvent = $true
    $w.FindName('CmbLang').SelectedIndex = if ($lang -eq 'en') { 1 } else { 0 }
    $script:SuppressLangEvent = $false
}

function Format-Score($v) {
    if ($null -eq $v) { return '--' }
    return ([Math]::Round([double]$v, 2)).ToString('0.##', [System.Globalization.CultureInfo]::InvariantCulture)
}
function Clamp-Score($v) { [Math]::Round([Math]::Max(1.0, [Math]::Min(9.9, $v)), 2) }

# --- Verdetto per componente (sui punteggi WinSAT, scala 1,0 - 9,9) ---------
function Get-Verdict($kind, $score) {
    $s = [double]$score
    switch ($kind) {
        'cpu' {
            if ($s -ge 8)   { return T 'cpu_hi' }
            elseif ($s -ge 6){ return T 'cpu_mid' }
            elseif ($s -ge 4){ return T 'cpu_ok' }
            else            { return T 'cpu_low' }
        }
        'ram' {
            if ($s -ge 8)   { return T 'ram_hi' }
            elseif ($s -ge 6){ return T 'ram_mid' }
            elseif ($s -ge 4){ return T 'ram_ok' }
            else            { return T 'ram_low' }
        }
        'disk' {
            if ($s -ge 8.5) { return T 'disk_vfast' }
            elseif ($s -ge 6){ return T 'disk_ssd' }
            elseif ($s -ge 4){ return T 'disk_ok' }
            else            { return T 'disk_slow' }
        }
        '3d'   { return T 'd3d' }
        'dwm'  {
            if ($s -ge 8)   { return T 'dwm_hi' }
            else            { return T 'dwm_ok' }
        }
    }
}

function Get-CpuAgeNote {
    try {
        $cpu = (Get-CimInstance Win32_Processor | Select-Object -First 1).Name
        $year = 0
        if ($cpu -match 'Ryzen\s+\d\s+(\d)') {
            $map = @{ 3=2019; 4=2021; 5=2020; 7=2022; 8=2024; 9=2024 }
            $ser = [int]$Matches[1]
            if ($map.ContainsKey($ser)) { $year = $map[$ser] }
        } elseif ($cpu -match 'i\d-(\d{2})') {
            $map2 = @{ 10=2020; 11=2021; 12=2022; 13=2023; 14=2024 }
            $gen = [int]$Matches[1]
            if ($map2.ContainsKey($gen)) { $year = $map2[$gen] }
        }
        if ($year -eq 0) { return '' }
        $age = (Get-Date).Year - $year
        if ($age -lt 3) { return '' }
        return (T 'cpu_age') -f $age
    } catch { return '' }
}

# --------------------------------------------------- Scheda video reale -----
# Legge la scheda video DALL'HARDWARE (Win32_VideoController + registro),
# non dai punteggi WinSAT: il punteggio 3D di WinSAT è un test DirectX di base
# e può risultare alto (9,9) anche su schede integrate che non reggono il
# gaming moderno. La memoria video reale si legge dal registro perché il campo
# AdapterRAM di WMI è limitato a 4 GB.
function Get-GpuInfo {
    $result = [pscustomobject]@{ Available = $false; Model = ''; Integrated = $true; Vram = $null; DriverDate = $null; All = @() }
    try {
        $gpus = @(Get-CimInstance Win32_VideoController -ErrorAction SilentlyContinue | Where-Object { $_.Name })
        if (-not $gpus) { return $result }

        # Memoria video reale dal registro (AdapterRAM di WMI si ferma a 4 GB)
        $regVram = @{}
        try {
            $base = 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}'
            Get-ChildItem $base -ErrorAction SilentlyContinue | ForEach-Object {
                $p = Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue
                if ($p.DriverDesc -and $p.'HardwareInformation.qwMemorySize') {
                    $regVram[$p.DriverDesc] = [double]$p.'HardwareInformation.qwMemorySize'
                }
            }
        } catch { Log-Dbg "gpu vram registry: $($_.Exception.Message)" }

        $list = foreach ($g in $gpus) {
            $name = [string]$g.Name
            # Scheda integrata: grafica dentro la CPU (Intel UHD/HD/Iris, Radeon integrated degli APU, ...)
            $isIntegrated = ($name -match 'Intel.*\b(UHD|HD|Iris|G[17]|P[17])') -or
                            ($name -match 'Radeon.*Graphics' -and $name -notmatch 'Radeon\s*(RX|Pro)') -or
                            ($name -match 'Vega\s*\d+\s*Graphics') -or
                            ($name -match 'Apple\s*M\d')
            # Intel Arc dedicata (es. A750/A770/B580) NON è integrata
            if ($name -match 'Intel.*Arc.*A\d{3}') { $isIntegrated = $false }
            if ($name -match 'Intel.*Arc.*B\d{3}') { $isIntegrated = $false }

            $vram = $null
            if ($regVram.ContainsKey($name)) { $vram = $regVram[$name] }
            elseif ($g.AdapterRAM) { $vram = [double]$g.AdapterRAM }

            [pscustomobject]@{ Name = $name; Integrated = $isIntegrated; Vram = $vram; DriverDate = $g.DriverDate }
        }

        # La scheda principale è quella dedicata, se presente; altrimenti l'integrata
        $primary = @($list | Where-Object { -not $_.Integrated }) | Select-Object -First 1
        if (-not $primary) { $primary = @($list)[0] }

        $result.Available  = $true
        $result.Model      = $primary.Name
        $result.Integrated = [bool]$primary.Integrated
        $result.Vram       = $primary.Vram
        $result.DriverDate = $primary.DriverDate
        $result.All        = @($list)
    } catch {
        Log-Dbg "gpu info error: $($_.Exception.Message)"
    }
    return $result
}

function Get-GpuVerdict($gpu) {
    if (-not $gpu.Available) { return T 'gpu_unavail' }
    if ($gpu.Integrated) { return T 'gpu_verd_integ' }
    if ($null -ne $gpu.Vram) {
        $gb = [Math]::Round($gpu.Vram / 1GB, 0)
        if ($gpu.Vram / 1GB -ge 12) { return (T 'gpu_hi')   -f $gb }
        if ($gpu.Vram / 1GB -ge 8)  { return (T 'gpu_mid')  -f $gb }
        if ($gpu.Vram / 1GB -ge 4)  { return (T 'gpu_base') -f $gb }
        return T 'gpu_low'
    }
    return T 'gpu_unknown'
}

function Update-Gauge([double]$score) {
    $pct = [Math]::Min($score / 10.0, 1.0)
    $dash = $pct * $script:Circumference
    $ring = $window.FindName('GaugeRing')
    $ring.StrokeDashArray = New-Object 'System.Windows.Media.DoubleCollection'
    $ring.StrokeDashArray.Add($dash)
    $ring.StrokeDashArray.Add($script:Circumference)
    $converter = New-Object System.Windows.Media.BrushConverter
    if ($score -ge 8)     { $ring.Stroke = $converter.ConvertFromString('#7DD3A0') }
    elseif ($score -ge 5) { $ring.Stroke = $converter.ConvertFromString('#5CC8FF') }
    else                  { $ring.Stroke = $converter.ConvertFromString('#FFB86B') }
}

function Animate-Bar($border, [double]$score, [double]$trackWidth) {
    $target = [Math]::Max(6.0, $trackWidth * [Math]::Min($score / 10.0, 1.0))
    $anim = New-Object System.Windows.Media.Animation.DoubleAnimation
    $anim.To = $target
    $anim.Duration = New-Object System.Windows.Duration([TimeSpan]::FromSeconds(0.8))
    $anim.EasingFunction = New-Object System.Windows.Media.Animation.CubicEase
    $border.BeginAnimation([System.Windows.Controls.Border]::WidthProperty, $anim)
}

function Show-Scores($res) {
    $script:LastResult = $res
    $w = $window
    $w.FindName('TxtScore').Text = Format-Score $res.Base
    Update-Gauge ([double]$res.Base)

    $map = @(
        @{ Row='RowCpu';  Bar='BarCpu';  Val='ValCpu';  ResV='ResValCpu';  ResD='ResDescCpu';  ResM='ResMetCpu';  Score=$res.CpuScore;  Kind='cpu';  Lab='lab_cpu' },
        @{ Row='RowRam';  Bar='BarRam';  Val='ValRam';  ResV='ResValRam';  ResD='ResDescRam';  ResM='ResMetRam';  Score=$res.RamScore;  Kind='ram';  Lab='lab_ram' },
        @{ Row='RowDisk'; Bar='BarDisk'; Val='ValDisk'; ResV='ResValDisk'; ResD='ResDescDisk'; ResM='ResMetDisk'; Score=$res.DiskScore; Kind='disk'; Lab='lab_disk' },
        @{ Row='Row3d';   Bar='Bar3d';   Val='Val3d';   ResV='ResVal3d';   ResD='ResDesc3d';   ResM='ResMet3d';   Score=$res.Gpu3DScore; Kind='3d';   Lab='lab_3d' },
        @{ Row='RowDwm';  Bar='BarDwm';  Val='ValDwm';  ResV='ResValDwm';  ResD='ResDescDwm';  ResM='ResMetDwm';  Score=$res.DwmScore;  Kind='dwm';  Lab='lab_dwm' }
    )
    foreach ($m in $map) {
        $valText = Format-Score $m.Score
        $w.FindName($m.Val).Text = $valText
        $w.FindName($m.ResV).Text = $valText
        $w.FindName($m.ResM).Text = T 'met'

        if ($null -ne $m.Score) {
            $verdict = Get-Verdict $m.Kind $m.Score
            $w.FindName($m.ResD).Text = $verdict
            $label = T $m.Lab
            $row = $w.FindName($m.Row)
            $row.ToolTip = "$label - $(T 'met') $valText`n`n$verdict"
            $border = $w.FindName($m.Bar)
            $track = $border.Parent
            $tw = $track.ActualWidth
            if ($tw -gt 20) { Animate-Bar $border ([double]$m.Score) $tw }
            else { $border.Width = [Math]::Max(6.0, 380 * [Math]::Min([double]$m.Score / 10.0, 1.0)) }
        }
    }

    # --- Scheda video reale (dall'hardware, non da WinSAT) ---
    $gpu = Get-GpuInfo
    if ($gpu.Available) {
        $w.FindName('ResGpuModel').Text  = $gpu.Model
        $w.FindName('ResGpuType').Text   = if ($gpu.Integrated) { T 'gpu_integ' } else { T 'gpu_ded' }
        if ($null -ne $gpu.Vram -and -not $gpu.Integrated) {
            $w.FindName('ResGpuVram').Text = "$([Math]::Round($gpu.Vram / 1GB, 1)) GB"
        } else {
            $w.FindName('ResGpuVram').Text = T 'gpu_shared'
        }
        $drv = if ($gpu.DriverDate) { $gpu.DriverDate.ToString('dd/MM/yyyy') } else { '?' }
        $w.FindName('ResGpuDriver').Text = $drv
        $w.FindName('ResDescGpu').Text = Get-GpuVerdict $gpu
        # Se ci sono più schede, elenca anche le altre (es. integrata + dedicata)
        $extra = @($gpu.All | Where-Object { $_.Name -ne $gpu.Model })
        if ($extra.Count -gt 0) {
            $extraText = foreach ($e in $extra) { if ($e.Integrated) { "$($e.Name) $(T 'other_integ')" } else { $e.Name } }
            $names = $extraText -join ', '
            $w.FindName('ResGpuDriver').Text = $drv + "  -  $(T 'other_cards'): $names"
        }
        Log-Dbg "gpu reale: $($gpu.Model) integrated=$($gpu.Integrated) vram=$($gpu.Vram)"
    } else {
        $w.FindName('ResGpuModel').Text = T 'gpu_none'
        $w.FindName('ResDescGpu').Text = T 'gpu_fail'
    }

    $w.FindName('TxtResScore').Text = Format-Score $res.Base
    $pcInfo = if ($res.Computer) { "$(T 'read_from') $($res.Computer)" } else { '' }
    $weakNames = ''
    if ($res.WeakestKeys -and $res.WeakestKeys.Count -gt 0) {
        $weakNames = (@($res.WeakestKeys) | ForEach-Object { T $_ }) -join " $(T 'sep_and') "
    } else { $weakNames = T 'weakest_generic' }
    $baseStr = [Math]::Round([double]$res.Base,2).ToString('0.##',[System.Globalization.CultureInfo]::InvariantCulture)
    $w.FindName('TxtResExplain').Text = (T 'res_score') -f $baseStr, $weakNames, $pcInfo, (Get-CpuAgeNote)
}

function Set-Status($text) { $window.FindName('TxtStatus').Text = $text }

# ------------------------------------------------------- Lettura WinSAT -----
# Costruisce il risultato dai dati grezzi di Win32_WinSAT.
# Ritorna $null se su questo PC non è mai stata eseguita una valutazione.
function New-ResultFromWinSat($ws) {
    try {
        $cpu  = [double]$ws.CPUScore
        $ram  = [double]$ws.MemoryScore
        $disk = [double]$ws.DiskScore
        $g3d  = [double]$ws.D3DScore
        $dwm  = [double]$ws.GraphicsScore
        if ($cpu -le 0 -and $ram -le 0 -and $disk -le 0 -and $g3d -le 0 -and $dwm -le 0) { return $null }

        $parts = @(
            @{ K='lab_cpu'; S=$cpu },
            @{ K='lab_ram'; S=$ram },
            @{ K='lab_disk'; S=$disk },
            @{ K='lab_3d'; S=$g3d },
            @{ K='lab_dwm'; S=$dwm }
        ) | Where-Object { $_.S -gt 0 }

        # Punteggio del sistema: WinSPRLevel se disponibile, altrimenti il minimo
        $base = [double]$ws.WinSPRLevel
        if ($base -le 0 -and $parts) { $base = ($parts | ForEach-Object { $_.S } | Measure-Object -Minimum).Minimum }
        if ($base -le 0) { return $null }

        $minS = ($parts | ForEach-Object { $_.S } | Measure-Object -Minimum).Minimum
        $weakestKeys = @($parts | Where-Object { $_.S -eq $minS } | ForEach-Object { $_.K })

        $res = [ordered]@{
            Base        = Clamp-Score $base
            CpuScore    = if ($cpu -gt 0) { Clamp-Score $cpu } else { $null }
            RamScore    = if ($ram -gt 0) { Clamp-Score $ram } else { $null }
            DiskScore   = if ($disk -gt 0) { Clamp-Score $disk } else { $null }
            Gpu3DScore  = if ($g3d -gt 0) { Clamp-Score $g3d } else { $null }
            DwmScore    = if ($dwm -gt 0) { Clamp-Score $dwm } else { $null }
            WeakestKeys = $weakestKeys
            Computer    = $env:COMPUTERNAME
            Date        = (Get-Date).ToString('dd/MM/yyyy HH:mm')
        }
        return $res
    } catch {
        Log-Dbg "winsat parse error: $($_.Exception.Message)"
        return $null
    }
}

# Esegue direttamente il comando Get-CimInstance Win32_WinSAT su questo PC
# e mostra i risultati nell'app (nessun dato salvato o inventato).
function Invoke-WinSatTest {
    $btn  = $window.FindName('BtnTest')
    $btn.IsEnabled = $false
    Set-Status (T 'st_running')
    try {
        $ws  = Get-CimInstance Win32_WinSAT -ErrorAction Stop
        $res = New-ResultFromWinSat $ws
        if ($null -eq $res) {
            Set-Status ((T 'st_no_score') -f $env:COMPUTERNAME)
            Log-Dbg 'nessun dato winsat'
        } else {
            Show-Scores $res
            Set-Status ((T 'st_done') -f $env:COMPUTERNAME, $res.Date)
            Log-Dbg "winsat ok base=$($res.Base) pc=$env:COMPUTERNAME"
        }
    } catch {
        Log-Dbg "winsat read error: $($_.Exception.Message)"
        Set-Status ((T 'st_err') -f $_.Exception.Message)
    } finally {
        $btn.IsEnabled = $true
    }
}

# --------------------------------------------------------------- Handlers --
$window.FindName('BtnTest').Add_Click({ Invoke-WinSatTest })

# Stesso comando, ma eseguito con privilegi di amministratore (richiede conferma UAC):
# il PowerShell elevato salva l'output in un file temporaneo che l'app legge e mostra.
$window.FindName('BtnTestAdmin').Add_Click({
    $btn = $window.FindName('BtnTestAdmin')
    $btn.IsEnabled = $false
    # percorso condiviso: scrivibile anche da un processo elevato con credenziali diverse
    $pubDir = if ($env:PUBLIC) { $env:PUBLIC } else { 'C:\Users\Public' }
    $tmp = Join-Path $pubDir 'pcscore_winsat_admin.json'
    Remove-Item $tmp -Force -ErrorAction SilentlyContinue
    Set-Status (T 'st_admin_run')
    try {
        $inner = "Get-CimInstance Win32_WinSAT | Select-Object CPUScore,MemoryScore,DiskScore,D3DScore,GraphicsScore,WinSPRLevel | ConvertTo-Json | Set-Content -Path '$tmp' -Encoding UTF8"
        Start-Process powershell -Verb RunAs -WindowStyle Hidden -ArgumentList '-NoProfile','-Command',$inner -Wait
        if (Test-Path $tmp) {
            $ws  = Get-Content $tmp -Raw | ConvertFrom-Json
            $res = New-ResultFromWinSat $ws
            if ($null -ne $res) {
                Show-Scores $res
                Set-Status ((T 'st_admin_done') -f $env:COMPUTERNAME, $res.Date)
                Log-Dbg "winsat admin ok base=$($res.Base)"
            } else {
                Set-Status ((T 'st_admin_no') -f $env:COMPUTERNAME)
            }
        } else {
            Set-Status (T 'st_admin_fail')
        }
    } catch {
        Log-Dbg "winsat admin error: $($_.Exception.Message)"
        Set-Status (T 'st_admin_err')
    } finally {
        Remove-Item $tmp -Force -ErrorAction SilentlyContinue
        $btn.IsEnabled = $true
    }
})

# Cambio lingua dal menu a tendina: salva la scelta e riscrive tutta l'interfaccia
$window.FindName('CmbLang').Add_SelectionChanged({
    if ($script:SuppressLangEvent) { return }
    $cmb = $window.FindName('CmbLang')
    $lang = if ($cmb.SelectedIndex -eq 1) { 'en' } else { 'it' }
    if ($lang -eq $script:Lang) { return }
    try { Set-Content -Path (Join-Path $script:AppDir 'pcscore_lang.txt') -Value $lang -Encoding ASCII -ErrorAction SilentlyContinue } catch { }
    Log-Dbg "lingua cambiata: $lang"
    Apply-Language $lang
    if ($script:LastResult) { Show-Scores $script:LastResult }
    Invoke-WinSatTest
})

$window.FindName('TabScore').Add_Click({
    $window.FindName('PnlScore').Visibility = [System.Windows.Visibility]::Visible
    $window.FindName('PnlResults').Visibility = [System.Windows.Visibility]::Collapsed
})
$window.FindName('TabResults').Add_Click({
    $window.FindName('PnlScore').Visibility = [System.Windows.Visibility]::Collapsed
    $window.FindName('PnlResults').Visibility = [System.Windows.Visibility]::Visible
})

# ------------------------------------------------------------ Init state ---
Apply-Language $script:Lang
Invoke-WinSatTest

# Centra la finestra (e non eccedere lo schermo su portatili piccoli) e portala in primo piano
try {
    $wa = [System.Windows.Forms.Screen]::PrimaryScreen.WorkArea
    if ($window.Height -gt $wa.Height - 8) { $window.Height = [Math]::Max(430, $wa.Height - 8) }
    if ($window.Width  -gt $wa.Width  - 8) { $window.Width  = [Math]::Max(560, $wa.Width  - 8) }
    $window.Left = [Math]::Max(0, ($wa.Width  - $window.Width)  / 2)
    $window.Top  = [Math]::Max(0, ($wa.Height - $window.Height) / 2)
} catch { }
$window.Topmost = $true
$window.Activate()
$window.Topmost = $false

$null = $window.ShowDialog()