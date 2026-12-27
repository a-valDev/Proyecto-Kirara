using Godot;

public partial class Main : Node2D
{
    public override void _Ready()
    {
        GD.Print("Kirara graphics preflight initialized");
    }

    public override void _Draw()
    {
        Vector2 size = GetViewportRect().Size;

        DrawCell(
            new Vector2(size.X * 0.25f, size.Y * 0.5f),
            new Color("#68B98A")
        );

        DrawCell(
            new Vector2(size.X * 0.50f, size.Y * 0.5f),
            new Color("#CB6078")
        );

        DrawCell(
            new Vector2(size.X * 0.75f, size.Y * 0.5f),
            new Color("#9985D8")
        );
    }

    private void DrawCell(Vector2 position, Color color)
    {
        DrawCircle(position, 78.0f,
            new Color(color.R, color.G, color.B, 0.15f));

        DrawCircle(position, 65.0f, color);

        DrawCircle(position, 49.0f,
            new Color("#142A38"));

        DrawCircle(position, 23.0f, color);
    }
}