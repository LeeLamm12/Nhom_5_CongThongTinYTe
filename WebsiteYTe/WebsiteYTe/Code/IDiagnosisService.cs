namespace WebsiteYTe.Code
{
    public class AiResult { public string Label; public double Confidence; }
    public interface IDiagnosisService { AiResult Analyze(byte[] image); }
}
