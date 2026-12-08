using System;

namespace WebsiteYTe.Code
{
    public class MockDiagnosisService : IDiagnosisService
    {
        private static readonly Random Rnd = new Random();
        private static readonly string[] Labels = { "Bình thường", "Nghi viêm phổi", "Nghi tràn dịch màng phổi" };

        public AiResult Analyze(byte[] image)
        {
            lock (Rnd)
                return new AiResult { Label = Labels[Rnd.Next(Labels.Length)], Confidence = Math.Round(0.60 + Rnd.NextDouble() * 0.38, 2) };
        }
    }
}
